;; Breast Milk Donation Registry Contract
;; Manages donor registration and milk donation tracking

(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u500))
(define-constant err-not-found (err u501))
(define-constant err-unauthorized (err u502))
(define-constant err-invalid-donor (err u503))
(define-constant err-not-approved (err u504))

(define-map milk-bank-staff principal bool)
(define-map donors
  principal
  {
    donor-name: (string-ascii 50),
    blood-type: (string-ascii 5),
    screening-date: uint,
    approval-status: (string-ascii 20),
    approved-by: principal,
    health-clearance: bool,
    total-donations: uint
  }
)

(define-map donation-records
  { donor: principal, donation-id: uint }
  {
    volume-ml: uint,
    collection-date: uint,
    expiry-date: uint,
    storage-location: (string-ascii 50),
    quality-grade: (string-ascii 10),
    pasteurized: bool,
    allocated-to: (optional principal),
    processed-by: principal
  }
)

(define-map donor-donation-count principal uint)

;; Authorize milk bank staff
(define-public (authorize-staff (staff principal))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (ok (map-set milk-bank-staff staff true))
  )
)

;; Register donor
(define-public (register-donor
  (donor-principal principal)
  (donor-name (string-ascii 50))
  (blood-type (string-ascii 5))
  (health-clearance bool))
  (begin
    (asserts! (default-to false (map-get? milk-bank-staff tx-sender)) err-unauthorized)
    (map-set donors
      donor-principal
      {
        donor-name: donor-name,
        blood-type: blood-type,
        screening-date: stacks-block-height,
        approval-status: "pending",
        approved-by: tx-sender,
        health-clearance: health-clearance,
        total-donations: u0
      }
    )
    (ok true)
  )
)

;; Approve donor
(define-public (approve-donor (donor-principal principal))
  (let ((donor-info (unwrap! (map-get? donors donor-principal) err-not-found)))
    (asserts! (default-to false (map-get? milk-bank-staff tx-sender)) err-unauthorized)
    (asserts! (get health-clearance donor-info) err-invalid-donor)
    (map-set donors
      donor-principal
      (merge donor-info {
        approval-status: "approved",
        approved-by: tx-sender
      })
    )
    (ok true)
  )
)

;; Record donation
(define-public (record-donation
  (donor principal)
  (volume-ml uint)
  (expiry-date uint)
  (storage-location (string-ascii 50))
  (quality-grade (string-ascii 10))
  (pasteurized bool))
  (let ((donor-info (unwrap! (map-get? donors donor) err-not-found))
        (donation-count (default-to u0 (map-get? donor-donation-count donor)))
        (new-donation-id (+ donation-count u1)))
    (asserts! (default-to false (map-get? milk-bank-staff tx-sender)) err-unauthorized)
    (asserts! (is-eq (get approval-status donor-info) "approved") err-not-approved)
    (map-set donation-records
      {donor: donor, donation-id: new-donation-id}
      {
        volume-ml: volume-ml,
        collection-date: stacks-block-height,
        expiry-date: expiry-date,
        storage-location: storage-location,
        quality-grade: quality-grade,
        pasteurized: pasteurized,
        allocated-to: none,
        processed-by: tx-sender
      }
    )
    (map-set donor-donation-count donor new-donation-id)
    (map-set donors
      donor
      (merge donor-info {total-donations: new-donation-id})
    )
    (ok new-donation-id)
  )
)

;; Allocate donation to recipient
(define-public (allocate-donation (donor principal) (donation-id uint) (recipient principal))
  (let ((donation (unwrap! (map-get? donation-records {donor: donor, donation-id: donation-id}) err-not-found)))
    (asserts! (default-to false (map-get? milk-bank-staff tx-sender)) err-unauthorized)
    (asserts! (is-none (get allocated-to donation)) err-invalid-donor)
    (map-set donation-records
      {donor: donor, donation-id: donation-id}
      (merge donation {allocated-to: (some recipient)})
    )
    (ok true)
  )
)

;; Get donor information
(define-read-only (get-donor-info (donor principal))
  (map-get? donors donor)
)

;; Get donation record
(define-read-only (get-donation-record (donor principal) (donation-id uint))
  (map-get? donation-records {donor: donor, donation-id: donation-id})
)

;; Get donor's total donations
(define-read-only (get-donor-donation-count (donor principal))
  (default-to u0 (map-get? donor-donation-count donor))
)

;; Check if donor is approved
(define-read-only (is-approved-donor (donor principal))
  (match (map-get? donors donor)
    donor-info (is-eq (get approval-status donor-info) "approved")
    false
  )
)

;; Check if staff is authorized
(define-read-only (is-authorized-staff (staff principal))
  (default-to false (map-get? milk-bank-staff staff))
)

;; Get available donations (not allocated)
(define-read-only (is-donation-available (donor principal) (donation-id uint))
  (match (map-get? donation-records {donor: donor, donation-id: donation-id})
    donation (and 
              (is-none (get allocated-to donation))
              (> (get expiry-date donation) stacks-block-height))
    false
  )
)