;; title: equine_therapy_program_registry
;; version: 1.0.0
;; summary: Smart contract for Equine Therapy Program Registry

(define-constant ERR-NOT-FOUND u404)
(define-constant ERR-UNAUTHORIZED u401)
(define-constant ERR-INVALID-INPUT u400)
(define-constant ERR-ALREADY-EXISTS u409)
(define-constant CONTRACT-OWNER tx-sender)

(define-data-var next-program-id uint u0)
(define-data-var program-count uint u0)

(define-map programs
  { program-id: uint }
  {
    name: (string-ascii 100),
    owner: principal,
    description: (string-ascii 256),
    location: (string-ascii 100),
    horses-count: uint,
    therapy-sessions: uint,
    active: bool,
    created-at: uint,
    updated-at: uint
  }
)

(define-map program-certifications
  { program-id: uint }
  {
    certified: bool,
    certification-body: (string-ascii 80),
    certification-date: uint
  }
)

(define-map therapist-registry
  { therapist-address: principal }
  {
    name: (string-ascii 100),
    program-id: uint,
    license-level: uint,
    active: bool,
    registered-at: uint
  }
)

(define-public (register-program (name (string-ascii 100)) (description (string-ascii 256)) (location (string-ascii 100)) (horses-count uint))
  (let
    (
      (program-id (var-get next-program-id))
    )
    (if (> (len name) u0)
      (begin
        (map-set programs
          { program-id: program-id }
          {
            name: name,
            owner: tx-sender,
            description: description,
            location: location,
            horses-count: horses-count,
            therapy-sessions: u0,
            active: true,
            created-at: burn-block-height,
            updated-at: burn-block-height
          }
        )
        (var-set next-program-id (+ program-id u1))
        (var-set program-count (+ (var-get program-count) u1))
        (ok program-id)
      )
      (err ERR-INVALID-INPUT)
    )
  )
)

(define-public (update-program (program-id uint) (sessions-completed uint))
  (let
    (
      (program (map-get? programs { program-id: program-id }))
    )
    (match program
      program-data
      (if (is-eq (get owner program-data) tx-sender)
        (begin
          (map-set programs
            { program-id: program-id }
            (merge program-data {
              therapy-sessions: sessions-completed,
              updated-at: burn-block-height
            })
          )
          (ok true)
        )
        (err ERR-UNAUTHORIZED)
      )
      (err ERR-NOT-FOUND)
    )
  )
)

(define-public (register-therapist (therapist-address principal) (name (string-ascii 100)) (program-id uint) (license-level uint))
  (let
    (
      (program (map-get? programs { program-id: program-id }))
    )
    (match program
      program-data
      (if (is-eq (get owner program-data) tx-sender)
        (begin
          (map-set therapist-registry
            { therapist-address: therapist-address }
            {
              name: name,
              program-id: program-id,
              license-level: license-level,
              active: true,
              registered-at: burn-block-height
            }
          )
          (ok true)
        )
        (err ERR-UNAUTHORIZED)
      )
      (err ERR-NOT-FOUND)
    )
  )
)

(define-public (certify-program (program-id uint) (certification-body (string-ascii 80)))
  (let
    (
      (program (map-get? programs { program-id: program-id }))
    )
    (match program
      program-data
      (if (is-eq (get owner program-data) tx-sender)
        (begin
          (map-set program-certifications
            { program-id: program-id }
            {
              certified: true,
              certification-body: certification-body,
              certification-date: burn-block-height
            }
          )
          (ok true)
        )
        (err ERR-UNAUTHORIZED)
      )
      (err ERR-NOT-FOUND)
    )
  )
)

(define-public (deactivate-program (program-id uint))
  (let
    (
      (program (map-get? programs { program-id: program-id }))
    )
    (match program
      program-data
      (if (is-eq (get owner program-data) tx-sender)
        (begin
          (map-set programs
            { program-id: program-id }
            (merge program-data {
              active: false,
              updated-at: burn-block-height
            })
          )
          (ok true)
        )
        (err ERR-UNAUTHORIZED)
      )
      (err ERR-NOT-FOUND)
    )
  )
)

(define-read-only (get-program (program-id uint))
  (map-get? programs { program-id: program-id })
)

(define-read-only (get-program-certification (program-id uint))
  (map-get? program-certifications { program-id: program-id })
)

(define-read-only (get-therapist-info (therapist-address principal))
  (map-get? therapist-registry { therapist-address: therapist-address })
)
