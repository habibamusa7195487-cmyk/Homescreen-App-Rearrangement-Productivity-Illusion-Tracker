;; widget-surface-area-to-distraction-index
;; Quantifies how glanceable info becomes constant glancing
;; Measures correlation between widget size and distraction patterns

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u200))
(define-constant err-not-found (err u201))
(define-constant err-invalid-input (err u202))
(define-constant err-unauthorized (err u203))
(define-constant err-already-exists (err u204))
(define-constant max-widgets-per-user u50)

;; Data structures
(define-map widget-users
  principal
  {
    total-widgets: uint,
    total-interactions: uint,
    total-surface-area: uint,
    registration-time: uint,
    tracking-active: bool
  }
)

(define-map widget-configs
  { user: principal, widget-id: uint }
  {
    widget-type: (string-ascii 50),
    width: uint,
    height: uint,
    screen-position: (string-ascii 20),
    creation-time: uint,
    intended-glance-frequency: uint,
    active: bool
  }
)

(define-map interaction-logs
  { user: principal, interaction-id: uint }
  {
    widget-id: uint,
    timestamp: uint,
    interaction-type: (string-ascii 30),
    duration: uint,
    was-productive: bool,
    led-to-app-open: bool
  }
)

(define-map distraction-metrics
  { user: principal, widget-id: uint }
  {
    total-glances: uint,
    intended-glances: uint,
    excess-glances: uint,
    average-duration: uint,
    distraction-score: uint,
    productivity-impact: int
  }
)

(define-map daily-summaries
  { user: principal, day: uint }
  {
    total-widget-interactions: uint,
    total-time-spent: uint,
    productive-interactions: uint,
    distraction-events: uint,
    focus-score: uint
  }
)

(define-map surface-area-analysis
  { user: principal, period: uint }
  {
    total-surface-area: uint,
    interaction-count: uint,
    distraction-index: uint,
    optimal-surface-area: uint,
    recommendation: (string-ascii 100)
  }
)

;; Data variables
(define-data-var total-widget-users uint u0)
(define-data-var total-widgets-tracked uint u0)
(define-data-var total-interactions-logged uint u0)

;; Private functions

(define-private (calculate-surface-area (width uint) (height uint))
  (* width height)
)

(define-private (calculate-distraction-index (excess uint) (intended uint))
  (if (is-eq intended u0)
    u0
    (/ (* excess u100) intended)
  )
)

(define-private (calculate-focus-score (productive uint) (total uint))
  (if (is-eq total u0)
    u100
    (/ (* productive u100) total)
  )
)

(define-private (is-user-registered (user principal))
  (is-some (map-get? widget-users user))
)

(define-private (get-productivity-impact (distraction-score uint))
  (if (<= distraction-score u20)
    5  ;; positive impact
    (if (<= distraction-score u50)
      0  ;; neutral
      -5 ;; negative impact
    )
  )
)

;; Public functions

;; Register as widget tracker user
(define-public (register-widget-user)
  (let
    ((user tx-sender))
    (asserts! (not (is-user-registered user)) err-already-exists)
    (map-set widget-users user {
      total-widgets: u0,
      total-interactions: u0,
      total-surface-area: u0,
      registration-time: stacks-block-height,
      tracking-active: true
    })
    (var-set total-widget-users (+ (var-get total-widget-users) u1))
    (ok true)
  )
)

;; Add a new widget configuration
(define-public (add-widget-config
  (widget-type (string-ascii 50))
  (width uint)
  (height uint)
  (position (string-ascii 20))
  (intended-frequency uint))
  (let
    (
      (user tx-sender)
      (user-data (unwrap! (map-get? widget-users user) err-not-found))
      (new-widget-id (+ (get total-widgets user-data) u1))
      (surface-area (calculate-surface-area width height))
    )
    (asserts! (get tracking-active user-data) err-unauthorized)
    (asserts! (< (get total-widgets user-data) max-widgets-per-user) err-invalid-input)
    (asserts! (and (> width u0) (> height u0)) err-invalid-input)
    
    (map-set widget-configs
      { user: user, widget-id: new-widget-id }
      {
        widget-type: widget-type,
        width: width,
        height: height,
        screen-position: position,
        creation-time: stacks-block-height,
        intended-glance-frequency: intended-frequency,
        active: true
      }
    )
    
    (map-set widget-users user
      (merge user-data {
        total-widgets: new-widget-id,
        total-surface-area: (+ (get total-surface-area user-data) surface-area)
      })
    )
    
    (var-set total-widgets-tracked (+ (var-get total-widgets-tracked) u1))
    (ok new-widget-id)
  )
)

;; Log a widget interaction
(define-public (log-interaction
  (widget-id uint)
  (interaction-type (string-ascii 30))
  (duration uint)
  (was-productive bool)
  (led-to-app bool))
  (let
    (
      (user tx-sender)
      (user-data (unwrap! (map-get? widget-users user) err-not-found))
      (interaction-id (+ (get total-interactions user-data) u1))
    )
    (asserts! (get tracking-active user-data) err-unauthorized)
    (asserts! (<= widget-id (get total-widgets user-data)) err-invalid-input)
    
    (map-set interaction-logs
      { user: user, interaction-id: interaction-id }
      {
        widget-id: widget-id,
        timestamp: stacks-block-height,
        interaction-type: interaction-type,
        duration: duration,
        was-productive: was-productive,
        led-to-app-open: led-to-app
      }
    )
    
    (map-set widget-users user
      (merge user-data {
        total-interactions: interaction-id
      })
    )
    
    (var-set total-interactions-logged (+ (var-get total-interactions-logged) u1))
    (ok interaction-id)
  )
)

;; Calculate and store distraction metrics for a widget
(define-public (calculate-widget-distraction
  (widget-id uint)
  (total-glances uint)
  (intended-glances uint)
  (avg-duration uint))
  (let
    (
      (user tx-sender)
      (user-data (unwrap! (map-get? widget-users user) err-not-found))
      (excess (if (> total-glances intended-glances)
                (- total-glances intended-glances)
                u0))
      (distraction-score (calculate-distraction-index excess intended-glances))
      (impact (get-productivity-impact distraction-score))
    )
    (asserts! (get tracking-active user-data) err-unauthorized)
    (asserts! (<= widget-id (get total-widgets user-data)) err-invalid-input)
    
    (map-set distraction-metrics
      { user: user, widget-id: widget-id }
      {
        total-glances: total-glances,
        intended-glances: intended-glances,
        excess-glances: excess,
        average-duration: avg-duration,
        distraction-score: distraction-score,
        productivity-impact: impact
      }
    )
    (ok distraction-score)
  )
)

;; Record daily summary
(define-public (record-daily-summary
  (day uint)
  (total-interactions uint)
  (time-spent uint)
  (productive-count uint)
  (distraction-count uint))
  (let
    (
      (user tx-sender)
      (user-data (unwrap! (map-get? widget-users user) err-not-found))
      (focus (calculate-focus-score productive-count total-interactions))
    )
    (asserts! (get tracking-active user-data) err-unauthorized)
    
    (map-set daily-summaries
      { user: user, day: day }
      {
        total-widget-interactions: total-interactions,
        total-time-spent: time-spent,
        productive-interactions: productive-count,
        distraction-events: distraction-count,
        focus-score: focus
      }
    )
    (ok focus)
  )
)

;; Analyze surface area impact
(define-public (analyze-surface-area
  (period uint)
  (interaction-count uint)
  (optimal-area uint)
  (recommendation (string-ascii 100)))
  (let
    (
      (user tx-sender)
      (user-data (unwrap! (map-get? widget-users user) err-not-found))
      (total-area (get total-surface-area user-data))
      (distraction-idx (if (is-eq total-area u0)
                         u0
                         (/ (* interaction-count u1000) total-area)))
    )
    (asserts! (get tracking-active user-data) err-unauthorized)
    
    (map-set surface-area-analysis
      { user: user, period: period }
      {
        total-surface-area: total-area,
        interaction-count: interaction-count,
        distraction-index: distraction-idx,
        optimal-surface-area: optimal-area,
        recommendation: recommendation
      }
    )
    (ok distraction-idx)
  )
)

;; Deactivate widget
(define-public (deactivate-widget (widget-id uint))
  (let
    (
      (user tx-sender)
      (user-data (unwrap! (map-get? widget-users user) err-not-found))
      (widget (unwrap! (map-get? widget-configs { user: user, widget-id: widget-id }) err-not-found))
    )
    (asserts! (get tracking-active user-data) err-unauthorized)
    (map-set widget-configs
      { user: user, widget-id: widget-id }
      (merge widget { active: false })
    )
    (ok true)
  )
)

;; Pause tracking
(define-public (pause-tracking)
  (let
    (
      (user tx-sender)
      (user-data (unwrap! (map-get? widget-users user) err-not-found))
    )
    (map-set widget-users user
      (merge user-data { tracking-active: false })
    )
    (ok true)
  )
)

;; Resume tracking
(define-public (resume-tracking)
  (let
    (
      (user tx-sender)
      (user-data (unwrap! (map-get? widget-users user) err-not-found))
    )
    (map-set widget-users user
      (merge user-data { tracking-active: true })
    )
    (ok true)
  )
)

;; Read-only functions

(define-read-only (get-widget-user (user principal))
  (ok (map-get? widget-users user))
)

(define-read-only (get-widget-config (user principal) (widget-id uint))
  (ok (map-get? widget-configs { user: user, widget-id: widget-id }))
)

(define-read-only (get-interaction-log (user principal) (interaction-id uint))
  (ok (map-get? interaction-logs { user: user, interaction-id: interaction-id }))
)

(define-read-only (get-distraction-metrics (user principal) (widget-id uint))
  (ok (map-get? distraction-metrics { user: user, widget-id: widget-id }))
)

(define-read-only (get-daily-summary (user principal) (day uint))
  (ok (map-get? daily-summaries { user: user, day: day }))
)

(define-read-only (get-surface-area-analysis (user principal) (period uint))
  (ok (map-get? surface-area-analysis { user: user, period: period }))
)

(define-read-only (get-total-widget-users)
  (ok (var-get total-widget-users))
)

(define-read-only (get-total-widgets-tracked)
  (ok (var-get total-widgets-tracked))
)

(define-read-only (get-total-interactions-logged)
  (ok (var-get total-interactions-logged))
)

(define-read-only (is-tracking-active (user principal))
  (match (map-get? widget-users user)
    user-data (ok (get tracking-active user-data))
    (ok false)
  )
)

;; title: widget-surface-area-to-distraction-index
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

