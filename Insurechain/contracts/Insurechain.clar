;; Insurechain

;; Define error constants with descriptive messages
(define-constant ERR_INVALID_COVERAGE_AMOUNT (err u100))
(define-constant ERR_INSUFFICIENT_TREASURY (err u101))
(define-constant ERR_REQUEST_NOT_FOUND (err u102))
(define-constant ERR_ACCESS_DENIED (err u103))
(define-constant ERR_ALREADY_PROTECTED (err u104))
(define-constant ERR_INVALID_ADDRESS (err u105))
(define-constant ERR_NO_PROTECTION_FOUND (err u106))
(define-constant ERR_ZERO_VALUE (err u107))
(define-constant ERR_REQUEST_ALREADY_HANDLED (err u108))
(define-constant ERR_TREASURY_DEPLETED (err u109))
(define-constant ERR_REQUEST_TIMEOUT (err u110))
(define-constant ERR_REQUEST_EXCEEDS_COVERAGE (err u111))

;; Define the protection protocol
(define-data-var protection-treasury uint u0)
(define-data-var protocol-admin principal tx-sender)
(define-map protected-accounts principal uint)
(define-map reimbursement-requests { requestor: principal, amount: uint } { status: (string-ascii 20), created-at: uint, disbursed-amount: uint })

;; Define the request timeout period (30 days in blocks, assuming 10-minute block times)
(define-constant REQUEST_TIMEOUT_PERIOD u4320)

;; Function to purchase protection coverage
(define-public (purchase-coverage (coverage-amount uint))
  (let ((buyer tx-sender))
    (asserts! (> coverage-amount u0) ERR_ZERO_VALUE)
    (asserts! (is-none (map-get? protected-accounts buyer)) ERR_ALREADY_PROTECTED)
    (match (stx-transfer? coverage-amount buyer (as-contract tx-sender))
      success (begin
        (var-set protection-treasury (+ (var-get protection-treasury) coverage-amount))
        (map-set protected-accounts buyer coverage-amount)
        (print { event: "coverage-purchased", protected-amount: coverage-amount, account: buyer })
        (ok true))
      error (err error))))

;; Function to submit a reimbursement request
(define-public (submit-reimbursement-request (request-amount uint))
  (let (
    (requestor tx-sender)
    (coverage-limit (default-to u0 (map-get? protected-accounts requestor)))
  )
    (asserts! (> request-amount u0) ERR_ZERO_VALUE)
    (asserts! (is-some (map-get? protected-accounts requestor)) ERR_NO_PROTECTION_FOUND)
    (asserts! (>= coverage-limit request-amount) ERR_INSUFFICIENT_TREASURY)
    (asserts! (is-none (map-get? reimbursement-requests { requestor: requestor, amount: request-amount })) ERR_REQUEST_ALREADY_HANDLED)
    (map-set reimbursement-requests { requestor: requestor, amount: request-amount } { status: "pending", created-at: stacks-block-height, disbursed-amount: u0 })
    (print { event: "request-submitted", requestor: requestor, request-amount: request-amount, created-at: stacks-block-height })
    (ok true)))

;; Helper function to calculate disbursement amount
(define-private (calculate-disbursement-amount (request-amount uint) (treasury-balance uint))
  (if (>= treasury-balance request-amount)
      request-amount
      treasury-balance))

;; Function to approve and process a reimbursement request
(define-public (approve-reimbursement (requestor principal) (request-amount uint))
  (let (
    (request-key { requestor: requestor, amount: request-amount })
    (request-data (unwrap! (map-get? reimbursement-requests request-key) ERR_REQUEST_NOT_FOUND))
    (treasury-balance (var-get protection-treasury))
    (coverage-limit (unwrap! (map-get? protected-accounts requestor) ERR_NO_PROTECTION_FOUND))
  )
    (asserts! (is-eq tx-sender (var-get protocol-admin)) ERR_ACCESS_DENIED)
    (asserts! (is-eq (get status request-data) "pending") ERR_REQUEST_ALREADY_HANDLED)
    (asserts! (> treasury-balance u0) ERR_TREASURY_DEPLETED)
    (asserts! (<= request-amount coverage-limit) ERR_REQUEST_EXCEEDS_COVERAGE)
    (asserts! (< (- stacks-block-height (get created-at request-data)) REQUEST_TIMEOUT_PERIOD) ERR_REQUEST_TIMEOUT)
    (let ((disbursement-amount (calculate-disbursement-amount request-amount treasury-balance)))
      (match (as-contract (stx-transfer? disbursement-amount tx-sender requestor))
        success (begin
          (var-set protection-treasury (- treasury-balance disbursement-amount))
          (if (< disbursement-amount request-amount)
              (map-set reimbursement-requests request-key { status: "partially-paid", created-at: stacks-block-height, disbursed-amount: disbursement-amount })
              (begin
                (map-delete reimbursement-requests request-key)
                (map-delete protected-accounts requestor)))
          (print { event: "request-approved", requestor: requestor, request-amount: request-amount, disbursement-amount: disbursement-amount })
          (ok disbursement-amount))
        error (err error)))))

;; Function to deny a reimbursement request
(define-public (deny-reimbursement (requestor principal) (request-amount uint))
  (let (
    (request-key { requestor: requestor, amount: request-amount })
    (request-data (unwrap! (map-get? reimbursement-requests request-key) ERR_REQUEST_NOT_FOUND))
  )
    (asserts! (is-eq tx-sender (var-get protocol-admin)) ERR_ACCESS_DENIED)
    (asserts! (is-eq (get status request-data) "pending") ERR_REQUEST_ALREADY_HANDLED)
    (asserts! (< (- stacks-block-height (get created-at request-data)) REQUEST_TIMEOUT_PERIOD) ERR_REQUEST_TIMEOUT)
    (map-set reimbursement-requests request-key { status: "denied", created-at: (get created-at request-data), disbursed-amount: u0 })
    (print { event: "request-denied", requestor: requestor, request-amount: request-amount })
    (ok true)))

;; Function to check and timeout a single request
(define-public (check-and-timeout-request (requestor principal) (request-amount uint))
  (let (
    (request-key { requestor: requestor, amount: request-amount })
    (request-data (unwrap! (map-get? reimbursement-requests request-key) ERR_REQUEST_NOT_FOUND))
  )
    (if (and (is-eq (get status request-data) "pending")
             (>= (- stacks-block-height (get created-at request-data)) REQUEST_TIMEOUT_PERIOD))
        (begin
          (map-set reimbursement-requests request-key { status: "expired", created-at: (get created-at request-data), disbursed-amount: u0 })
          (print { event: "request-expired", requestor: requestor, request-amount: request-amount })
          (ok true))
        (ok false))))

;; Function to transfer protocol administration
(define-public (transfer-admin-rights (new-admin principal))
  (begin
    (asserts! (is-eq tx-sender (var-get protocol-admin)) ERR_ACCESS_DENIED)
    (asserts! (not (is-eq new-admin 'SP000000000000000000002Q6VF78)) ERR_INVALID_ADDRESS)
    (print { event: "admin-transferred", previous-admin: (var-get protocol-admin), new-admin: new-admin })
    (ok (var-set protocol-admin new-admin))))

;; Function to get the current treasury balance
(define-read-only (get-treasury-balance)
  (ok (var-get protection-treasury)))

;; Function to check if an account has protection coverage
(define-read-only (has-protection (account principal))
  (is-some (map-get? protected-accounts account)))

;; Function to get the coverage amount for an account
(define-read-only (get-coverage-amount (account principal))
  (ok (default-to u0 (map-get? protected-accounts account))))

;; Function to get the request status for an account
(define-read-only (get-request-status (requestor principal) (request-amount uint))
  (match (map-get? reimbursement-requests { requestor: requestor, amount: request-amount })
    request-data (ok { status: (get status request-data), created-at: (get created-at request-data), disbursed-amount: (get disbursed-amount request-data) })
    ERR_REQUEST_NOT_FOUND))