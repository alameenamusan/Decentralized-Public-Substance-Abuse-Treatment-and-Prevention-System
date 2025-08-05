;; Medication-Assisted Treatment Contract
;; Manages methadone and suboxone distribution programs

;; Constants
(define-constant CONTRACT-OWNER tx-sender)
(define-constant ERR-NOT-AUTHORIZED (err u200))
(define-constant ERR-PATIENT-NOT-FOUND (err u201))
(define-constant ERR-MEDICATION-NOT-FOUND (err u202))
(define-constant ERR-INSUFFICIENT-INVENTORY (err u203))
(define-constant ERR-INVALID-DOSAGE (err u204))
(define-constant ERR-INVALID-INPUT (err u205))
(define-constant ERR-PRESCRIPTION-EXISTS (err u206))

;; Data Variables
(define-data-var next-patient-id uint u1)
(define-data-var next-prescription-id uint u1)

;; Data Maps
(define-map medications
  { medication-name: (string-ascii 50) }
  {
    total-inventory: uint,
    available-inventory: uint,
    unit-cost: uint,
    requires-prescription: bool,
    active: bool
  }
)

(define-map patients
  { patient-id: uint }
  {
    patient-hash: (buff 32),
    enrollment-date: uint,
    treatment-type: (string-ascii 50),
    status: (string-ascii 20),
    provider: principal,
    last-visit: uint
  }
)

(define-map prescriptions
  { prescription-id: uint }
  {
    patient-id: uint,
    medication-name: (string-ascii 50),
    dosage: uint,
    frequency: uint,
    start-date: uint,
    end-date: uint,
    prescriber: principal,
    active: bool
  }
)

(define-map medication-dispensing
  { patient-id: uint, medication-name: (string-ascii 50) }
  {
    last-dispensed: uint,
    total-dispensed: uint,
    next-due: uint
  }
)

(define-map authorized-providers
  { provider: principal }
  { authorized: bool }
)

(define-map treatment-outcomes
  { patient-id: uint }
  {
    treatment-start: uint,
    days-in-treatment: uint,
    compliance-rate: uint,
    last-assessment: uint
  }
)

;; Authorization Functions
(define-private (is-contract-owner)
  (is-eq tx-sender CONTRACT-OWNER)
)

(define-private (is-authorized-provider)
  (default-to false (get authorized (map-get? authorized-providers { provider: tx-sender })))
)

(define-private (is-patient-provider (patient-id uint))
  (match (map-get? patients { patient-id: patient-id })
    patient (is-eq tx-sender (get provider patient))
    false
  )
)

;; Public Functions

;; Initialize medication inventory
(define-public (add-medication (medication-name (string-ascii 50)) (initial-inventory uint) (unit-cost uint) (requires-prescription bool))
  (begin
    (asserts! (is-contract-owner) ERR-NOT-AUTHORIZED)
    (asserts! (> (len medication-name) u0) ERR-INVALID-INPUT)
    (asserts! (is-none (map-get? medications { medication-name: medication-name })) ERR-INVALID-INPUT)

    (map-set medications
      { medication-name: medication-name }
      {
        total-inventory: initial-inventory,
        available-inventory: initial-inventory,
        unit-cost: unit-cost,
        requires-prescription: requires-prescription,
        active: true
      }
    )
    (ok true)
  )
)

;; Update medication inventory
(define-public (update-inventory (medication-name (string-ascii 50)) (new-total uint) (unit-cost uint))
  (let ((medication (unwrap! (map-get? medications { medication-name: medication-name }) ERR-MEDICATION-NOT-FOUND)))
    (asserts! (is-contract-owner) ERR-NOT-AUTHORIZED)
    (asserts! (>= new-total (- (get total-inventory medication) (get available-inventory medication))) ERR-INVALID-INPUT)

    (let ((dispensed (- (get total-inventory medication) (get available-inventory medication)))
          (new-available (- new-total dispensed)))
      (map-set medications
        { medication-name: medication-name }
        (merge medication {
          total-inventory: new-total,
          available-inventory: new-available,
          unit-cost: unit-cost
        })
      )
    )
    (ok true)
  )
)

;; Enroll patient in treatment program
(define-public (enroll-patient (patient-hash (buff 32)) (treatment-type (string-ascii 50)))
  (let ((patient-id (var-get next-patient-id)))
    (asserts! (is-authorized-provider) ERR-NOT-AUTHORIZED)
    (asserts! (> (len treatment-type) u0) ERR-INVALID-INPUT)

    (map-set patients
      { patient-id: patient-id }
      {
        patient-hash: patient-hash,
        enrollment-date: block-height,
        treatment-type: treatment-type,
        status: "active",
        provider: tx-sender,
        last-visit: block-height
      }
    )

    (map-set treatment-outcomes
      { patient-id: patient-id }
      {
        treatment-start: block-height,
        days-in-treatment: u0,
        compliance-rate: u100,
        last-assessment: block-height
      }
    )

    (var-set next-patient-id (+ patient-id u1))
    (ok patient-id)
  )
)

;; Create prescription
(define-public (create-prescription (patient-id uint) (medication-name (string-ascii 50)) (dosage uint) (frequency uint) (duration-days uint))
  (let ((prescription-id (var-get next-prescription-id))
        (patient (unwrap! (map-get? patients { patient-id: patient-id }) ERR-PATIENT-NOT-FOUND))
        (medication (unwrap! (map-get? medications { medication-name: medication-name }) ERR-MEDICATION-NOT-FOUND)))

    (asserts! (is-patient-provider patient-id) ERR-NOT-AUTHORIZED)
    (asserts! (> dosage u0) ERR-INVALID-DOSAGE)
    (asserts! (> frequency u0) ERR-INVALID-INPUT)
    (asserts! (> duration-days u0) ERR-INVALID-INPUT)

    (map-set prescriptions
      { prescription-id: prescription-id }
      {
        patient-id: patient-id,
        medication-name: medication-name,
        dosage: dosage,
        frequency: frequency,
        start-date: block-height,
        end-date: (+ block-height duration-days),
        prescriber: tx-sender,
        active: true
      }
    )

    (var-set next-prescription-id (+ prescription-id u1))
    (ok prescription-id)
  )
)

;; Dispense medication
(define-public (dispense-medication (patient-id uint) (medication-name (string-ascii 50)) (quantity uint))
  (let ((patient (unwrap! (map-get? patients { patient-id: patient-id }) ERR-PATIENT-NOT-FOUND))
        (medication (unwrap! (map-get? medications { medication-name: medication-name }) ERR-MEDICATION-NOT-FOUND))
        (dispensing-record (default-to { last-dispensed: u0, total-dispensed: u0, next-due: u0 }
                          (map-get? medication-dispensing { patient-id: patient-id, medication-name: medication-name }))))

    (asserts! (is-patient-provider patient-id) ERR-NOT-AUTHORIZED)
    (asserts! (>= (get available-inventory medication) quantity) ERR-INSUFFICIENT-INVENTORY)
    (asserts! (> quantity u0) ERR-INVALID-INPUT)

    ;; Update medication inventory
    (map-set medications
      { medication-name: medication-name }
      (merge medication { available-inventory: (- (get available-inventory medication) quantity) })
    )

    ;; Update dispensing record
    (map-set medication-dispensing
      { patient-id: patient-id, medication-name: medication-name }
      {
        last-dispensed: block-height,
        total-dispensed: (+ (get total-dispensed dispensing-record) quantity),
        next-due: (+ block-height u1)
      }
    )

    ;; Update patient last visit
    (map-set patients
      { patient-id: patient-id }
      (merge patient { last-visit: block-height })
    )

    (ok true)
  )
)

;; Update treatment compliance
(define-public (update-compliance (patient-id uint) (compliance-rate uint))
  (let ((outcomes (unwrap! (map-get? treatment-outcomes { patient-id: patient-id }) ERR-PATIENT-NOT-FOUND)))
    (asserts! (is-patient-provider patient-id) ERR-NOT-AUTHORIZED)
    (asserts! (<= compliance-rate u100) ERR-INVALID-INPUT)

    (let ((days-in-treatment (- block-height (get treatment-start outcomes))))
      (map-set treatment-outcomes
        { patient-id: patient-id }
        (merge outcomes {
          days-in-treatment: days-in-treatment,
          compliance-rate: compliance-rate,
          last-assessment: block-height
        })
      )
    )
    (ok true)
  )
)

;; Authorize healthcare provider
(define-public (authorize-provider (provider principal))
  (begin
    (asserts! (is-contract-owner) ERR-NOT-AUTHORIZED)
    (map-set authorized-providers
      { provider: provider }
      { authorized: true }
    )
    (ok true)
  )
)

;; Read-only Functions

;; Get medication information
(define-read-only (get-medication (medication-name (string-ascii 50)))
  (map-get? medications { medication-name: medication-name })
)

;; Get patient information
(define-read-only (get-patient (patient-id uint))
  (map-get? patients { patient-id: patient-id })
)

;; Get prescription information
(define-read-only (get-prescription (prescription-id uint))
  (map-get? prescriptions { prescription-id: prescription-id })
)

;; Get dispensing record
(define-read-only (get-dispensing-record (patient-id uint) (medication-name (string-ascii 50)))
  (map-get? medication-dispensing { patient-id: patient-id, medication-name: medication-name })
)

;; Get treatment outcomes
(define-read-only (get-treatment-outcomes (patient-id uint))
  (map-get? treatment-outcomes { patient-id: patient-id })
)

;; Check medication availability
(define-read-only (check-availability (medication-name (string-ascii 50)) (required-quantity uint))
  (match (map-get? medications { medication-name: medication-name })
    medication (ok (>= (get available-inventory medication) required-quantity))
    ERR-MEDICATION-NOT-FOUND
  )
)

;; Get inventory status
(define-read-only (get-inventory-status (medication-name (string-ascii 50)))
  (match (map-get? medications { medication-name: medication-name })
    medication
      (ok {
        available: (get available-inventory medication),
        total: (get total-inventory medication),
        utilization-rate: (if (> (get total-inventory medication) u0)
                           (/ (* (- (get total-inventory medication) (get available-inventory medication)) u100) (get total-inventory medication))
                           u0)
      })
    ERR-MEDICATION-NOT-FOUND
  )
)

;; Calculate treatment cost
(define-read-only (calculate-treatment-cost (patient-id uint) (medication-name (string-ascii 50)) (quantity uint))
  (match (map-get? medications { medication-name: medication-name })
    medication (ok (* quantity (get unit-cost medication)))
    ERR-MEDICATION-NOT-FOUND
  )
)
