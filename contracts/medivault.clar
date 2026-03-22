;; MediVault: On-Chain Patient Health Record Vault
;; A secure blockchain-based health record management system
;; Built on Stacks using Clarity smart contracts

;; Error codes
(define-constant ERR_UNAUTHORIZED (err u100))
(define-constant ERR_PATIENT_NOT_FOUND (err u101))
(define-constant ERR_DOCTOR_NOT_FOUND (err u102))
(define-constant ERR_RECORD_NOT_FOUND (err u103))
(define-constant ERR_PERMISSION_DENIED (err u104))
(define-constant ERR_INVALID_INPUT (err u105))
(define-constant ERR_ALREADY_EXISTS (err u106))
(define-constant ERR_EMERGENCY_ONLY (err u107))
(define-constant ERR_INVALID_ROLE (err u108))
(define-constant ERR_RECORD_LOCKED (err u109))

;; Role constants
(define-constant ROLE_PATIENT u1)
(define-constant ROLE_DOCTOR u2)
(define-constant ROLE_ADMIN u3)
(define-constant ROLE_EMERGENCY u4)

;; Record status constants
(define-constant STATUS_ACTIVE u1)
(define-constant STATUS_ARCHIVED u2)
(define-constant STATUS_LOCKED u3)

;; Contract owner
(define-constant CONTRACT_OWNER tx-sender)

;; Data structures

;; Patient profile structure
(define-map patients
  { patient-id: principal }
  {
    name: (string-ascii 100),
    date-of-birth: (string-ascii 10),
    emergency-contact: (string-ascii 200),
    blood-type: (string-ascii 3),
    allergies: (string-ascii 500),
    created-at: uint,
    last-updated: uint,
    status: uint
  }
)

;; Healthcare provider structure
(define-map doctors
  { doctor-id: principal }
  {
    name: (string-ascii 100),
    license-number: (string-ascii 50),
    specialization: (string-ascii 100),
    hospital: (string-ascii 200),
    verified: bool,
    created-at: uint,
    role: uint
  }
)

;; Medical record structure
(define-map medical-records
  { record-id: uint }
  {
    patient-id: principal,
    doctor-id: principal,
    record-type: (string-ascii 50),
    diagnosis: (string-ascii 1000),
    treatment: (string-ascii 1000),
    medications: (string-ascii 500),
    notes: (string-ascii 2000),
    encryption-key-hash: (buff 32),
    created-at: uint,
    last-updated: uint,
    status: uint
  }
)

;; Access permissions structure
(define-map permissions
  { patient-id: principal, doctor-id: principal }
  {
    granted: bool,
    granted-at: uint,
    expires-at: (optional uint),
    access-level: uint,
    granted-by: principal
  }
)

;; Access log structure for audit trail
(define-map access-logs
  { log-id: uint }
  {
    accessor: principal,
    patient-id: principal,
    record-id: (optional uint),
    action: (string-ascii 50),
    timestamp: uint,
    success: bool
  }
)

;; Emergency access log
(define-map emergency-access-logs
  { emergency-id: uint }
  {
    doctor-id: principal,
    patient-id: principal,
    reason: (string-ascii 500),
    timestamp: uint,
    approved-by: (optional principal)
  }
)

;; System counters
(define-data-var record-counter uint u0)
(define-data-var log-counter uint u0)
(define-data-var emergency-counter uint u0)

;; System settings
(define-data-var emergency-access-enabled bool true)
(define-data-var max-record-size uint u5000)

;; Patient Management Functions

;; Register a new patient
(define-public (register-patient 
    (name (string-ascii 100))
    (date-of-birth (string-ascii 10))
    (emergency-contact (string-ascii 200))
    (blood-type (string-ascii 3))
    (allergies (string-ascii 500))
  )
  (let
    (
      (patient-id tx-sender)
    )
    (asserts! (> (len name) u0) ERR_INVALID_INPUT)
    (asserts! (> (len date-of-birth) u0) ERR_INVALID_INPUT)
    (asserts! (is-none (map-get? patients { patient-id: patient-id })) ERR_ALREADY_EXISTS)
    
    (map-set patients 
      { patient-id: patient-id }
      {
        name: name,
        date-of-birth: date-of-birth,
        emergency-contact: emergency-contact,
        blood-type: blood-type,
        allergies: allergies,
        created-at: stacks-block-height,
        last-updated: stacks-block-height,
        status: STATUS_ACTIVE
      }
    )
    
    ;; Log the registration
    (unwrap! (log-access "PATIENT_REGISTERED" patient-id none true) ERR_UNAUTHORIZED)
    
    (ok true)
  )
)

;; Update patient profile
(define-public (update-patient-profile
    (emergency-contact (string-ascii 200))
    (allergies (string-ascii 500))
  )
  (let
    (
      (patient-id tx-sender)
      (patient-data (unwrap! (map-get? patients { patient-id: patient-id }) ERR_PATIENT_NOT_FOUND))
    )
    (map-set patients
      { patient-id: patient-id }
      (merge patient-data {
        emergency-contact: emergency-contact,
        allergies: allergies,
        last-updated: stacks-block-height
      })
    )
    
    (unwrap! (log-access "PATIENT_UPDATED" patient-id none true) ERR_UNAUTHORIZED)
    (ok true)
  )
)

;; Healthcare Provider Management Functions

;; Register a new doctor
(define-public (register-doctor
    (name (string-ascii 100))
    (license-number (string-ascii 50))
    (specialization (string-ascii 100))
    (hospital (string-ascii 200))
  )
  (let
    (
      (doctor-id tx-sender)
    )
    (asserts! (> (len name) u0) ERR_INVALID_INPUT)
    (asserts! (> (len license-number) u0) ERR_INVALID_INPUT)
    (asserts! (is-none (map-get? doctors { doctor-id: doctor-id })) ERR_ALREADY_EXISTS)
    
    (map-set doctors
      { doctor-id: doctor-id }
      {
        name: name,
        license-number: license-number,
        specialization: specialization,
        hospital: hospital,
        verified: false,
        created-at: stacks-block-height,
        role: ROLE_DOCTOR
      }
    )
    
    (unwrap! (log-access "DOCTOR_REGISTERED" doctor-id none true) ERR_UNAUTHORIZED)
    (ok true)
  )
)

;; Verify a doctor (admin only)
(define-public (verify-doctor (doctor-id principal))
  (let
    (
      (doctor-data (unwrap! (map-get? doctors { doctor-id: doctor-id }) ERR_DOCTOR_NOT_FOUND))
    )
    (asserts! (is-admin tx-sender) ERR_UNAUTHORIZED)
    
    (map-set doctors
      { doctor-id: doctor-id }
      (merge doctor-data { verified: true })
    )
    
    (unwrap! (log-access "DOCTOR_VERIFIED" doctor-id none true) ERR_UNAUTHORIZED)
    (ok true)
  )
)

;; Medical Record Management Functions

;; Create a new medical record
(define-public (create-medical-record
    (patient-id principal)
    (record-type (string-ascii 50))
    (diagnosis (string-ascii 1000))
    (treatment (string-ascii 1000))
    (medications (string-ascii 500))
    (notes (string-ascii 2000))
    (encryption-key-hash (buff 32))
  )
  (let
    (
      (doctor-id tx-sender)
      (record-id (+ (var-get record-counter) u1))
      (doctor-data (unwrap! (map-get? doctors { doctor-id: doctor-id }) ERR_DOCTOR_NOT_FOUND))
      (patient-data (unwrap! (map-get? patients { patient-id: patient-id }) ERR_PATIENT_NOT_FOUND))
    )
    ;; Verify doctor is verified and has permissions or it's an emergency
    (asserts! (get verified doctor-data) ERR_UNAUTHORIZED)
    (asserts! 
      (or 
        (has-permission patient-id doctor-id)
        (is-emergency-access doctor-id)
      ) 
      ERR_PERMISSION_DENIED
    )
    
    (asserts! (> (len record-type) u0) ERR_INVALID_INPUT)
    (asserts! (> (len diagnosis) u0) ERR_INVALID_INPUT)
    
    ;; Create the record
    (map-set medical-records
      { record-id: record-id }
      {
        patient-id: patient-id,
        doctor-id: doctor-id,
        record-type: record-type,
        diagnosis: diagnosis,
        treatment: treatment,
        medications: medications,
        notes: notes,
        encryption-key-hash: encryption-key-hash,
        created-at: stacks-block-height,
        last-updated: stacks-block-height,
        status: STATUS_ACTIVE
      }
    )
    
    ;; Update counter
    (var-set record-counter record-id)
    
    ;; Log the action
    (unwrap! (log-access "RECORD_CREATED" patient-id (some record-id) true) ERR_UNAUTHORIZED)
    
    (ok record-id)
  )
)

;; Update an existing medical record
(define-public (update-medical-record
    (record-id uint)
    (diagnosis (string-ascii 1000))
    (treatment (string-ascii 1000))
    (medications (string-ascii 500))
    (notes (string-ascii 2000))
  )
  (let
    (
      (doctor-id tx-sender)
      (record-data (unwrap! (map-get? medical-records { record-id: record-id }) ERR_RECORD_NOT_FOUND))
      (patient-id (get patient-id record-data))
    )
    ;; Only the original doctor or authorized doctor can update
    (asserts! 
      (or 
        (is-eq doctor-id (get doctor-id record-data))
        (has-permission patient-id doctor-id)
      ) 
      ERR_PERMISSION_DENIED
    )
    
    (asserts! (is-eq (get status record-data) STATUS_ACTIVE) ERR_RECORD_LOCKED)
    
    (map-set medical-records
      { record-id: record-id }
      (merge record-data {
        diagnosis: diagnosis,
        treatment: treatment,
        medications: medications,
        notes: notes,
        last-updated: stacks-block-height
      })
    )
    
    (unwrap! (log-access "RECORD_UPDATED" patient-id (some record-id) true) ERR_UNAUTHORIZED)
    (ok true)
  )
)

;; Access Control Functions

;; Grant access permission to a doctor
(define-public (grant-access
    (doctor-id principal)
    (expires-at (optional uint))
    (access-level uint)
  )
  (let
    (
      (patient-id tx-sender)
    )
    (asserts! (is-some (map-get? patients { patient-id: patient-id })) ERR_PATIENT_NOT_FOUND)
    (asserts! (is-some (map-get? doctors { doctor-id: doctor-id })) ERR_DOCTOR_NOT_FOUND)
    (asserts! (<= access-level u3) ERR_INVALID_INPUT)
    
    (map-set permissions
      { patient-id: patient-id, doctor-id: doctor-id }
      {
        granted: true,
        granted-at: stacks-block-height,
        expires-at: expires-at,
        access-level: access-level,
        granted-by: patient-id
      }
    )
    
    (unwrap! (log-access "ACCESS_GRANTED" patient-id none true) ERR_UNAUTHORIZED)
    (ok true)
  )
)

;; Revoke access permission
(define-public (revoke-access (doctor-id principal))
  (let
    (
      (patient-id tx-sender)
      (permission-data (map-get? permissions { patient-id: patient-id, doctor-id: doctor-id }))
    )
    (asserts! (is-some permission-data) ERR_PERMISSION_DENIED)
    
    (map-delete permissions { patient-id: patient-id, doctor-id: doctor-id })
    
    (unwrap! (log-access "ACCESS_REVOKED" patient-id none true) ERR_UNAUTHORIZED)
    (ok true)
  )
)

;; Emergency Access Functions

;; Emergency access to patient records
(define-public (emergency-access
    (patient-id principal)
    (reason (string-ascii 500))
  )
  (let
    (
      (doctor-id tx-sender)
      (emergency-id (+ (var-get emergency-counter) u1))
      (doctor-data (unwrap! (map-get? doctors { doctor-id: doctor-id }) ERR_DOCTOR_NOT_FOUND))
    )
    (asserts! (var-get emergency-access-enabled) ERR_EMERGENCY_ONLY)
    (asserts! (get verified doctor-data) ERR_UNAUTHORIZED)
    (asserts! (> (len reason) u10) ERR_INVALID_INPUT)
    
    ;; Log emergency access
    (map-set emergency-access-logs
      { emergency-id: emergency-id }
      {
        doctor-id: doctor-id,
        patient-id: patient-id,
        reason: reason,
        timestamp: stacks-block-height,
        approved-by: none
      }
    )
    
    (var-set emergency-counter emergency-id)
    
    (unwrap! (log-access "EMERGENCY_ACCESS" patient-id none true) ERR_UNAUTHORIZED)
    (ok emergency-id)
  )
)

;; Read Functions

;; Get patient profile
(define-read-only (get-patient (patient-id principal))
  (map-get? patients { patient-id: patient-id })
)

;; Get doctor profile
(define-read-only (get-doctor (doctor-id principal))
  (map-get? doctors { doctor-id: doctor-id })
)

;; Get medical record (with access control)
(define-read-only (get-medical-record (record-id uint))
  (let
    (
      (record-data (map-get? medical-records { record-id: record-id }))
      (caller tx-sender)
    )
    (match record-data
      record
      (let
        (
          (patient-id (get patient-id record))
        )
        ;; Check if caller has access
        (if (or 
              (is-eq caller patient-id)
              (has-permission patient-id caller)
              (is-admin caller)
            )
          (some record)
          none
        )
      )
      none
    )
  )
)

;; Get access permission status
(define-read-only (get-permission (patient-id principal) (doctor-id principal))
  (map-get? permissions { patient-id: patient-id, doctor-id: doctor-id })
)

;; Helper Functions

;; Check if user has admin role
(define-read-only (is-admin (user principal))
  (is-eq user CONTRACT_OWNER)
)

;; Check if doctor has permission to access patient data
(define-read-only (has-permission (patient-id principal) (doctor-id principal))
  (let
    (
      (permission (map-get? permissions { patient-id: patient-id, doctor-id: doctor-id }))
    )
    (match permission
      perm
      (and
        (get granted perm)
        (match (get expires-at perm)
          expires (>= expires stacks-block-height)
          true
        )
      )
      false
    )
  )
)

;; Check if it's emergency access
(define-read-only (is-emergency-access (doctor-id principal))
  (let
    (
      (doctor-data (map-get? doctors { doctor-id: doctor-id }))
    )
    (match doctor-data
      doctor
      (and
        (get verified doctor)
        (var-get emergency-access-enabled)
      )
      false
    )
  )
)

;; Log access attempts
(define-private (log-access 
    (action (string-ascii 50))
    (patient-id principal)
    (record-id (optional uint))
    (success bool)
  )
  (let
    (
      (log-id (+ (var-get log-counter) u1))
    )
    (map-set access-logs
      { log-id: log-id }
      {
        accessor: tx-sender,
        patient-id: patient-id,
        record-id: record-id,
        action: action,
        timestamp: stacks-block-height,
        success: success
      }
    )
    
    (var-set log-counter log-id)
    (ok log-id)
  )
)

;; Admin Functions

;; Toggle emergency access
(define-public (toggle-emergency-access)
  (begin
    (asserts! (is-admin tx-sender) ERR_UNAUTHORIZED)
    (var-set emergency-access-enabled (not (var-get emergency-access-enabled)))
    (ok (var-get emergency-access-enabled))
  )
)

;; Get system stats
(define-read-only (get-system-stats)
  {
    total-records: (var-get record-counter),
    total-logs: (var-get log-counter),
    emergency-access-enabled: (var-get emergency-access-enabled),
    contract-owner: CONTRACT_OWNER
  }
)

;; title: medivault
;; version:
;; summary:
;; description:

;; traits
;;

;; token definitions
;;

;; constants
;;

;; data vars
;;

;; data maps
;;

;; public functions
;;

;; read only functions
;;

;; private functions
;;

