;; Parenting Resource Hub Contract
;; Manages parent community, childcare services, resource sharing, and child development tracking

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-already-exists (err u102))
(define-constant err-unauthorized (err u103))
(define-constant err-invalid-input (err u104))
(define-constant err-not-available (err u105))
(define-constant err-already-booked (err u106))

;; Data Variables
(define-data-var parent-id-nonce uint u0)
(define-data-var provider-id-nonce uint u0)
(define-data-var group-id-nonce uint u0)
(define-data-var resource-id-nonce uint u0)
(define-data-var booking-id-nonce uint u0)
(define-data-var milestone-id-nonce uint u0)
(define-data-var event-id-nonce uint u0)

;; Data Maps

;; Parent profiles
(define-map parents
  { parent-id: uint }
  {
    address: principal,
    name: (string-ascii 100),
    children-count: uint,
    interests: (list 5 (string-ascii 50)),
    location: (string-ascii 100),
    active: bool,
    registration-block: uint
  }
)

(define-map parent-by-address
  { address: principal }
  { parent-id: uint }
)

;; Childcare service providers
(define-map providers
  { provider-id: uint }
  {
    address: principal,
    name: (string-ascii 100),
    service-type: (string-ascii 50),
    credentials: (string-ascii 200),
    rating: uint,
    reviews-count: uint,
    verified: bool,
    active: bool,
    registration-block: uint
  }
)

(define-map provider-by-address
  { address: principal }
  { provider-id: uint }
)

;; Support groups
(define-map support-groups
  { group-id: uint }
  {
    name: (string-ascii 100),
    description: (string-ascii 300),
    organizer-id: uint,
    focus-area: (string-ascii 50),
    member-count: uint,
    active: bool,
    created-block: uint
  }
)

;; Group memberships
(define-map group-memberships
  { group-id: uint, parent-id: uint }
  {
    joined-block: uint,
    active: bool
  }
)

;; Shared resources (educational materials, equipment)
(define-map resources
  { resource-id: uint }
  {
    owner-id: uint,
    title: (string-ascii 100),
    description: (string-ascii 300),
    resource-type: (string-ascii 50),
    available: bool,
    borrower-id: uint,
    created-block: uint
  }
)

;; Service bookings
(define-map bookings
  { booking-id: uint }
  {
    parent-id: uint,
    provider-id: uint,
    service-description: (string-ascii 200),
    status: (string-ascii 20),
    booking-block: uint,
    completion-block: uint
  }
)

;; Child development milestones
(define-map milestones
  { milestone-id: uint }
  {
    parent-id: uint,
    child-index: uint,
    milestone-type: (string-ascii 50),
    description: (string-ascii 200),
    age-months: uint,
    recorded-block: uint
  }
)

;; Community events (playdates, meetups)
(define-map events
  { event-id: uint }
  {
    organizer-id: uint,
    title: (string-ascii 100),
    description: (string-ascii 300),
    location: (string-ascii 100),
    event-block: uint,
    max-participants: uint,
    current-participants: uint,
    active: bool
  }
)

;; Event participants
(define-map event-participants
  { event-id: uint, parent-id: uint }
  {
    joined-block: uint
  }
)

;; Provider reviews
(define-map provider-reviews
  { provider-id: uint, parent-id: uint }
  {
    rating: uint,
    comment: (string-ascii 200),
    review-block: uint
  }
)

;; Read-only functions

(define-read-only (get-parent (parent-id uint))
  (map-get? parents { parent-id: parent-id })
)

(define-read-only (get-parent-by-address (address principal))
  (match (map-get? parent-by-address { address: address })
    entry (map-get? parents { parent-id: (get parent-id entry) })
    none
  )
)

(define-read-only (get-provider (provider-id uint))
  (map-get? providers { provider-id: provider-id })
)

(define-read-only (get-support-group (group-id uint))
  (map-get? support-groups { group-id: group-id })
)

(define-read-only (get-resource (resource-id uint))
  (map-get? resources { resource-id: resource-id })
)

(define-read-only (get-booking (booking-id uint))
  (map-get? bookings { booking-id: booking-id })
)

(define-read-only (get-milestone (milestone-id uint))
  (map-get? milestones { milestone-id: milestone-id })
)

(define-read-only (get-event (event-id uint))
  (map-get? events { event-id: event-id })
)

;; Public functions

;; Register as a parent
(define-public (register-parent 
    (name (string-ascii 100)) 
    (children-count uint) 
    (interests (list 5 (string-ascii 50)))
    (location (string-ascii 100)))
  (let
    (
      (parent-id (var-get parent-id-nonce))
      (caller tx-sender)
    )
    (asserts! (is-none (map-get? parent-by-address { address: caller })) err-already-exists)
    (asserts! (> children-count u0) err-invalid-input)
    
    (map-set parents
      { parent-id: parent-id }
      {
        address: caller,
        name: name,
        children-count: children-count,
        interests: interests,
        location: location,
        active: true,
        registration-block: stacks-block-height
      }
    )
    
    (map-set parent-by-address
      { address: caller }
      { parent-id: parent-id }
    )
    
    (var-set parent-id-nonce (+ parent-id u1))
    (ok parent-id)
  )
)

;; Register as a childcare provider
(define-public (register-provider 
    (name (string-ascii 100)) 
    (service-type (string-ascii 50)) 
    (credentials (string-ascii 200)))
  (let
    (
      (provider-id (var-get provider-id-nonce))
      (caller tx-sender)
    )
    (asserts! (is-none (map-get? provider-by-address { address: caller })) err-already-exists)
    
    (map-set providers
      { provider-id: provider-id }
      {
        address: caller,
        name: name,
        service-type: service-type,
        credentials: credentials,
        rating: u0,
        reviews-count: u0,
        verified: false,
        active: true,
        registration-block: stacks-block-height
      }
    )
    
    (map-set provider-by-address
      { address: caller }
      { provider-id: provider-id }
    )
    
    (var-set provider-id-nonce (+ provider-id u1))
    (ok provider-id)
  )
)

;; Verify a provider (contract owner only)
(define-public (verify-provider (provider-id uint))
  (let
    (
      (provider (unwrap! (map-get? providers { provider-id: provider-id }) err-not-found))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    
    (map-set providers
      { provider-id: provider-id }
      (merge provider { verified: true })
    )
    
    (ok true)
  )
)

;; Create a support group
(define-public (create-support-group 
    (name (string-ascii 100)) 
    (description (string-ascii 300)) 
    (focus-area (string-ascii 50)))
  (let
    (
      (group-id (var-get group-id-nonce))
      (caller tx-sender)
      (parent-lookup (unwrap! (map-get? parent-by-address { address: caller }) err-not-found))
      (parent-id (get parent-id parent-lookup))
    )
    (map-set support-groups
      { group-id: group-id }
      {
        name: name,
        description: description,
        organizer-id: parent-id,
        focus-area: focus-area,
        member-count: u1,
        active: true,
        created-block: stacks-block-height
      }
    )
    
    (map-set group-memberships
      { group-id: group-id, parent-id: parent-id }
      {
        joined-block: stacks-block-height,
        active: true
      }
    )
    
    (var-set group-id-nonce (+ group-id u1))
    (ok group-id)
  )
)

;; Join a support group
(define-public (join-support-group (group-id uint))
  (let
    (
      (caller tx-sender)
      (parent-lookup (unwrap! (map-get? parent-by-address { address: caller }) err-not-found))
      (parent-id (get parent-id parent-lookup))
      (group (unwrap! (map-get? support-groups { group-id: group-id }) err-not-found))
    )
    (asserts! (get active group) err-invalid-input)
    (asserts! (is-none (map-get? group-memberships { group-id: group-id, parent-id: parent-id })) err-already-exists)
    
    (map-set group-memberships
      { group-id: group-id, parent-id: parent-id }
      {
        joined-block: stacks-block-height,
        active: true
      }
    )
    
    (map-set support-groups
      { group-id: group-id }
      (merge group { member-count: (+ (get member-count group) u1) })
    )
    
    (ok true)
  )
)

;; Share a resource
(define-public (share-resource 
    (title (string-ascii 100)) 
    (description (string-ascii 300)) 
    (resource-type (string-ascii 50)))
  (let
    (
      (resource-id (var-get resource-id-nonce))
      (caller tx-sender)
      (parent-lookup (unwrap! (map-get? parent-by-address { address: caller }) err-not-found))
      (parent-id (get parent-id parent-lookup))
    )
    (map-set resources
      { resource-id: resource-id }
      {
        owner-id: parent-id,
        title: title,
        description: description,
        resource-type: resource-type,
        available: true,
        borrower-id: u0,
        created-block: stacks-block-height
      }
    )
    
    (var-set resource-id-nonce (+ resource-id u1))
    (ok resource-id)
  )
)

;; Borrow a resource
(define-public (borrow-resource (resource-id uint))
  (let
    (
      (caller tx-sender)
      (parent-lookup (unwrap! (map-get? parent-by-address { address: caller }) err-not-found))
      (parent-id (get parent-id parent-lookup))
      (resource (unwrap! (map-get? resources { resource-id: resource-id }) err-not-found))
    )
    (asserts! (get available resource) err-not-available)
    (asserts! (not (is-eq (get owner-id resource) parent-id)) err-invalid-input)
    
    (map-set resources
      { resource-id: resource-id }
      (merge resource {
        available: false,
        borrower-id: parent-id
      })
    )
    
    (ok true)
  )
)

;; Return a borrowed resource
(define-public (return-resource (resource-id uint))
  (let
    (
      (caller tx-sender)
      (parent-lookup (unwrap! (map-get? parent-by-address { address: caller }) err-not-found))
      (parent-id (get parent-id parent-lookup))
      (resource (unwrap! (map-get? resources { resource-id: resource-id }) err-not-found))
    )
    (asserts! (is-eq (get borrower-id resource) parent-id) err-unauthorized)
    
    (map-set resources
      { resource-id: resource-id }
      (merge resource {
        available: true,
        borrower-id: u0
      })
    )
    
    (ok true)
  )
)

;; Book a childcare service
(define-public (book-service (provider-id uint) (service-description (string-ascii 200)))
  (let
    (
      (booking-id (var-get booking-id-nonce))
      (caller tx-sender)
      (parent-lookup (unwrap! (map-get? parent-by-address { address: caller }) err-not-found))
      (parent-id (get parent-id parent-lookup))
      (provider (unwrap! (map-get? providers { provider-id: provider-id }) err-not-found))
    )
    (asserts! (get active provider) err-invalid-input)
    
    (map-set bookings
      { booking-id: booking-id }
      {
        parent-id: parent-id,
        provider-id: provider-id,
        service-description: service-description,
        status: "pending",
        booking-block: stacks-block-height,
        completion-block: u0
      }
    )
    
    (var-set booking-id-nonce (+ booking-id u1))
    (ok booking-id)
  )
)

;; Complete a booking
(define-public (complete-booking (booking-id uint))
  (let
    (
      (caller tx-sender)
      (booking (unwrap! (map-get? bookings { booking-id: booking-id }) err-not-found))
      (provider (unwrap! (map-get? providers { provider-id: (get provider-id booking) }) err-not-found))
    )
    (asserts! (is-eq caller (get address provider)) err-unauthorized)
    (asserts! (is-eq (get status booking) "pending") err-invalid-input)
    
    (map-set bookings
      { booking-id: booking-id }
      (merge booking {
        status: "completed",
        completion-block: stacks-block-height
      })
    )
    
    (ok true)
  )
)

;; Record a child development milestone
(define-public (record-milestone 
    (child-index uint) 
    (milestone-type (string-ascii 50)) 
    (description (string-ascii 200)) 
    (age-months uint))
  (let
    (
      (milestone-id (var-get milestone-id-nonce))
      (caller tx-sender)
      (parent-lookup (unwrap! (map-get? parent-by-address { address: caller }) err-not-found))
      (parent-id (get parent-id parent-lookup))
      (parent (unwrap! (map-get? parents { parent-id: parent-id }) err-not-found))
    )
    (asserts! (< child-index (get children-count parent)) err-invalid-input)
    
    (map-set milestones
      { milestone-id: milestone-id }
      {
        parent-id: parent-id,
        child-index: child-index,
        milestone-type: milestone-type,
        description: description,
        age-months: age-months,
        recorded-block: stacks-block-height
      }
    )
    
    (var-set milestone-id-nonce (+ milestone-id u1))
    (ok milestone-id)
  )
)

;; Create a community event
(define-public (create-event 
    (title (string-ascii 100)) 
    (description (string-ascii 300)) 
    (location (string-ascii 100)) 
    (event-block uint) 
    (max-participants uint))
  (let
    (
      (event-id (var-get event-id-nonce))
      (caller tx-sender)
      (parent-lookup (unwrap! (map-get? parent-by-address { address: caller }) err-not-found))
      (parent-id (get parent-id parent-lookup))
    )
    (asserts! (> max-participants u0) err-invalid-input)
    
    (map-set events
      { event-id: event-id }
      {
        organizer-id: parent-id,
        title: title,
        description: description,
        location: location,
        event-block: event-block,
        max-participants: max-participants,
        current-participants: u1,
        active: true
      }
    )
    
    (map-set event-participants
      { event-id: event-id, parent-id: parent-id }
      {
        joined-block: stacks-block-height
      }
    )
    
    (var-set event-id-nonce (+ event-id u1))
    (ok event-id)
  )
)

;; Join an event
(define-public (join-event (event-id uint))
  (let
    (
      (caller tx-sender)
      (parent-lookup (unwrap! (map-get? parent-by-address { address: caller }) err-not-found))
      (parent-id (get parent-id parent-lookup))
      (event (unwrap! (map-get? events { event-id: event-id }) err-not-found))
    )
    (asserts! (get active event) err-invalid-input)
    (asserts! (< (get current-participants event) (get max-participants event)) err-invalid-input)
    (asserts! (is-none (map-get? event-participants { event-id: event-id, parent-id: parent-id })) err-already-exists)
    
    (map-set event-participants
      { event-id: event-id, parent-id: parent-id }
      {
        joined-block: stacks-block-height
      }
    )
    
    (map-set events
      { event-id: event-id }
      (merge event { current-participants: (+ (get current-participants event) u1) })
    )
    
    (ok true)
  )
)

;; Review a provider
(define-public (review-provider (provider-id uint) (rating uint) (comment (string-ascii 200)))
  (let
    (
      (caller tx-sender)
      (parent-lookup (unwrap! (map-get? parent-by-address { address: caller }) err-not-found))
      (parent-id (get parent-id parent-lookup))
      (provider (unwrap! (map-get? providers { provider-id: provider-id }) err-not-found))
    )
    (asserts! (<= rating u5) err-invalid-input)
    (asserts! (> rating u0) err-invalid-input)
    
    (map-set provider-reviews
      { provider-id: provider-id, parent-id: parent-id }
      {
        rating: rating,
        comment: comment,
        review-block: stacks-block-height
      }
    )
    
    (let
      (
        (new-reviews-count (+ (get reviews-count provider) u1))
        (new-rating (/ (+ (* (get rating provider) (get reviews-count provider)) rating) new-reviews-count))
      )
      (map-set providers
        { provider-id: provider-id }
        (merge provider {
          rating: new-rating,
          reviews-count: new-reviews-count
        })
      )
    )
    
    (ok true)
  )
)

;; title: parenting-resource-hub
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

