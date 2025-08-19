;; Secure Communication Contract
;; Manages encrypted messaging and document sharing for forensic investigations

;; Constants
(define-constant CONTRACT-OWNER tx-sender)
(define-constant ERR-NOT-AUTHORIZED (err u300))
(define-constant ERR-MESSAGE-NOT-FOUND (err u301))
(define-constant ERR-INVALID-RECIPIENT (err u302))
(define-constant ERR-DOCUMENT-NOT-FOUND (err u303))
(define-constant ERR-ACCESS-DENIED (err u304))
(define-constant ERR-INVALID-ENCRYPTION-KEY (err u305))

;; Data Variables
(define-data-var next-message-id uint u1)
(define-data-var next-document-id uint u1)
(define-data-var contract-admin principal CONTRACT-OWNER)

;; Data Maps
(define-map secure-messages
  { message-id: uint }
  {
    case-id: uint,
    sender: principal,
    recipient: principal,
    subject: (string-ascii 200),
    encrypted-content: (string-ascii 2000),
    encryption-method: (string-ascii 50),
    timestamp: uint,
    read-status: bool,
    read-timestamp: (optional uint),
    priority: (string-ascii 10),
    message-type: (string-ascii 30)
  }
)

(define-map shared-documents
  { document-id: uint }
  {
    case-id: uint,
    title: (string-ascii 200),
    description: (string-ascii 500),
    file-hash: (string-ascii 64),
    encryption-key-hash: (string-ascii 64),
    shared-by: principal,
    created-timestamp: uint,
    document-type: (string-ascii 50),
    size-bytes: uint,
    access-level: (string-ascii 20)
  }
)

(define-map document-access-permissions
  { document-id: uint, user: principal }
  {
    permission-type: (string-ascii 20),
    granted-by: principal,
    granted-timestamp: uint,
    expiry-timestamp: (optional uint),
    access-count: uint,
    last-access: (optional uint)
  }
)

(define-map communication-audit-log
  { case-id: uint, sequence: uint }
  {
    event-type: (string-ascii 50),
    actor: principal,
    target: (optional principal),
    description: (string-ascii 300),
    timestamp: uint,
    related-id: (optional uint),
    ip-address: (optional (string-ascii 45))
  }
)

(define-map user-encryption-keys
  { user: principal }
  {
    public-key: (string-ascii 500),
    key-created: uint,
    key-status: (string-ascii 20),
    last-updated: uint
  }
)

(define-map case-communication-settings
  { case-id: uint }
  {
    encryption-required: bool,
    retention-period: uint,
    auto-delete: bool,
    access-logging: bool,
    authorized-participants: (list 50 principal)
  }
)

;; Private Functions
(define-private (is-case-participant (case-id uint) (user principal))
  (match (map-get? case-communication-settings { case-id: case-id })
    settings
    (is-some (index-of (get authorized-participants settings) user))
    false
  )
)

(define-private (log-communication-event
  (case-id uint)
  (event-type (string-ascii 50))
  (description (string-ascii 300))
  (target (optional principal))
  (related-id (optional uint))
)
  (let ((sequence (default-to u0 (get access-count (map-get? document-access-permissions { document-id: u1, user: tx-sender })))))
    (map-set communication-audit-log
      { case-id: case-id, sequence: sequence }
      {
        event-type: event-type,
        actor: tx-sender,
        target: target,
        description: description,
        timestamp: block-height,
        related-id: related-id,
        ip-address: none
      }
    )
  )
)

(define-private (is-valid-message-type (message-type (string-ascii 30)))
  (or
    (is-eq message-type "standard")
    (or
      (is-eq message-type "urgent")
      (or
        (is-eq message-type "confidential")
        (is-eq message-type "system-notification")
      )
    )
  )
)

(define-private (can-access-document (document-id uint) (user principal))
  (is-some (map-get? document-access-permissions { document-id: document-id, user: user }))
)

;; Public Functions

;; Setup case communication settings
(define-public (setup-case-communication
  (case-id uint)
  (encryption-required bool)
  (retention-period uint)
  (authorized-participants (list 50 principal))
)
  (begin
    (asserts! (is-case-participant case-id tx-sender) ERR-NOT-AUTHORIZED)

    (map-set case-communication-settings
      { case-id: case-id }
      {
        encryption-required: encryption-required,
        retention-period: retention-period,
        auto-delete: false,
        access-logging: true,
        authorized-participants: authorized-participants
      }
    )

    (log-communication-event case-id "settings-updated" "Communication settings configured" none none)
    (ok true)
  )
)

;; Register user encryption key
(define-public (register-encryption-key (public-key (string-ascii 500)))
  (begin
    (map-set user-encryption-keys
      { user: tx-sender }
      {
        public-key: public-key,
        key-created: block-height,
        key-status: "active",
        last-updated: block-height
      }
    )
    (ok true)
  )
)

;; Send secure message
(define-public (send-message
  (case-id uint)
  (recipient principal)
  (subject (string-ascii 200))
  (encrypted-content (string-ascii 2000))
  (encryption-method (string-ascii 50))
  (priority (string-ascii 10))
  (message-type (string-ascii 30))
)
  (let ((message-id (var-get next-message-id)))
    (begin
      (asserts! (is-case-participant case-id tx-sender) ERR-NOT-AUTHORIZED)
      (asserts! (is-case-participant case-id recipient) ERR-INVALID-RECIPIENT)
      (asserts! (is-valid-message-type message-type) ERR-NOT-AUTHORIZED)

      ;; Create message
      (map-set secure-messages
        { message-id: message-id }
        {
          case-id: case-id,
          sender: tx-sender,
          recipient: recipient,
          subject: subject,
          encrypted-content: encrypted-content,
          encryption-method: encryption-method,
          timestamp: block-height,
          read-status: false,
          read-timestamp: none,
          priority: priority,
          message-type: message-type
        }
      )

      ;; Log communication event
      (log-communication-event case-id "message-sent" subject (some recipient) (some message-id))

      (var-set next-message-id (+ message-id u1))
      (ok message-id)
    )
  )
)

;; Mark message as read
(define-public (mark-message-read (message-id uint))
  (match (map-get? secure-messages { message-id: message-id })
    message-data
    (begin
      (asserts! (is-eq tx-sender (get recipient message-data)) ERR-NOT-AUTHORIZED)

      ;; Update message
      (map-set secure-messages
        { message-id: message-id }
        (merge message-data {
          read-status: true,
          read-timestamp: (some block-height)
        })
      )

      ;; Log event
      (log-communication-event (get case-id message-data) "message-read" "Message marked as read" (some (get sender message-data)) (some message-id))

      (ok true)
    )
    ERR-MESSAGE-NOT-FOUND
  )
)

;; Share document
(define-public (share-document
  (case-id uint)
  (title (string-ascii 200))
  (description (string-ascii 500))
  (file-hash (string-ascii 64))
  (encryption-key-hash (string-ascii 64))
  (document-type (string-ascii 50))
  (size-bytes uint)
  (access-level (string-ascii 20))
)
  (let ((document-id (var-get next-document-id)))
    (begin
      (asserts! (is-case-participant case-id tx-sender) ERR-NOT-AUTHORIZED)

      ;; Create document record
      (map-set shared-documents
        { document-id: document-id }
        {
          case-id: case-id,
          title: title,
          description: description,
          file-hash: file-hash,
          encryption-key-hash: encryption-key-hash,
          shared-by: tx-sender,
          created-timestamp: block-height,
          document-type: document-type,
          size-bytes: size-bytes,
          access-level: access-level
        }
      )

      ;; Grant access to sharer
      (map-set document-access-permissions
        { document-id: document-id, user: tx-sender }
        {
          permission-type: "owner",
          granted-by: tx-sender,
          granted-timestamp: block-height,
          expiry-timestamp: none,
          access-count: u0,
          last-access: none
        }
      )

      ;; Log event
      (log-communication-event case-id "document-shared" title none (some document-id))

      (var-set next-document-id (+ document-id u1))
      (ok document-id)
    )
  )
)

;; Grant document access
(define-public (grant-document-access
  (document-id uint)
  (user principal)
  (permission-type (string-ascii 20))
  (expiry-timestamp (optional uint))
)
  (match (map-get? shared-documents { document-id: document-id })
    document-data
    (begin
      (asserts! (is-eq tx-sender (get shared-by document-data)) ERR-NOT-AUTHORIZED)
      (asserts! (is-case-participant (get case-id document-data) user) ERR-INVALID-RECIPIENT)

      ;; Grant access
      (map-set document-access-permissions
        { document-id: document-id, user: user }
        {
          permission-type: permission-type,
          granted-by: tx-sender,
          granted-timestamp: block-height,
          expiry-timestamp: expiry-timestamp,
          access-count: u0,
          last-access: none
        }
      )

      ;; Log event
      (log-communication-event (get case-id document-data) "access-granted" permission-type (some user) (some document-id))

      (ok true)
    )
    ERR-DOCUMENT-NOT-FOUND
  )
)

;; Read-only Functions

;; Get message details
(define-read-only (get-message (message-id uint))
  (map-get? secure-messages { message-id: message-id })
)

;; Get document details
(define-read-only (get-document (document-id uint))
  (map-get? shared-documents { document-id: document-id })
)

;; Get document access permissions
(define-read-only (get-document-access (document-id uint) (user principal))
  (map-get? document-access-permissions { document-id: document-id, user: user })
)

;; Get communication audit log
(define-read-only (get-audit-log (case-id uint) (sequence uint))
  (map-get? communication-audit-log { case-id: case-id, sequence: sequence })
)

;; Get user encryption key
(define-read-only (get-user-key (user principal))
  (map-get? user-encryption-keys { user: user })
)

;; Get case communication settings
(define-read-only (get-case-settings (case-id uint))
  (map-get? case-communication-settings { case-id: case-id })
)

;; Check if user can access document
(define-read-only (can-user-access-document (document-id uint) (user principal))
  (can-access-document document-id user)
)
