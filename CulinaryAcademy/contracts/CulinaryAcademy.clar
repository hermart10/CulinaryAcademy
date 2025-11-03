;; CulinaryAcademy - Multi-Course Recipe Development Contract
;; A comprehensive Clarity smart contract for managing culinary courses with chef governance
;; Built for Stacks blockchain

;; ==================== CONSTANTS ====================

(define-constant head-chef tx-sender)
(define-constant err-head-chef-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-unauthorized (err u102))
(define-constant err-invalid-input (err u103))
(define-constant err-insufficient-ingredients (err u104))
(define-constant err-already-exists (err u105))
(define-constant err-invalid-preparation (err u106))
(define-constant err-course-not-cooking (err u107))
(define-constant err-dish-prepared (err u108))
(define-constant err-insufficient-ratings (err u109))
(define-constant err-kitchen-closed (err u110))

(define-constant min-rating-percentage u60)
(define-constant culinary-stars u10)
(define-constant max-recipe-length u256)

;; Course status constants
(define-constant prep-planning u0)
(define-constant prep-cooking u1)
(define-constant prep-tasting u2)
(define-constant prep-served u3)
(define-constant prep-discontinued u4)

;; ==================== DATA VARIABLES ====================

(define-data-var kitchen-closed bool false)
(define-data-var current-course-id uint u1)
(define-data-var total-courses uint u0)
(define-data-var total-dishes uint u0)
(define-data-var total-ingredients uint u0)
(define-data-var available-ingredients uint u0)

;; ==================== DATA MAPS ====================

;; Course data structure
(define-map courses 
  { course-id: uint }
  {
    menu-name: (string-ascii 64),
    cuisine-notes: (string-ascii 256),
    ingredient-budget: uint,
    service-time: uint,
    preparation: uint,
    sous-chef: principal,
    finished-dishes: uint,
    total-dishes: uint,
    taste-ratings: uint,
    required-ratings: uint,
    created-at: uint
  }
)

;; Dish data structure
(define-map dishes
  { dish-id: uint }
  {
    course-id: uint,
    recipe-details: (string-ascii 256),
    chef-assigned: principal,
    compensation: uint,
    prepared: bool,
    plated-at: uint,
    created-at: uint
  }
)

;; Chef data structure
(define-map chefs
  { chef: principal }
  {
    culinary-style: (string-ascii 32),
    enrolled-at: uint,
    is-active: bool,
    star-rating: uint
  }
)

;; Course ratings
(define-map course-ratings
  { course-id: uint, critic: principal }
  { rated: bool }
)

;; Chef earnings
(define-map earnings
  { chef: principal }
  { amount: uint }
)

;; Chef list for iteration
(define-data-var chef-count uint u0)
(define-map chef-roster
  { index: uint }
  { chef: principal }
)

;; ==================== PRIVATE FUNCTIONS ====================

(define-private (is-head-chef)
  (is-eq tx-sender head-chef)
)

(define-private (is-chef (user principal))
  (match (map-get? chefs { chef: user })
    chef-data (get is-active chef-data)
    false
  )
)

(define-private (is-sous-chef (course-id uint) (user principal))
  (match (map-get? courses { course-id: course-id })
    course-data (is-eq (get sous-chef course-data) user)
    false
  )
)

(define-private (is-valid-prep-transition (old-prep uint) (new-prep uint))
  (or
    ;; Planning -> Cooking
    (and (is-eq old-prep prep-planning) (is-eq new-prep prep-cooking))
    ;; Cooking -> Tasting
    (and (is-eq old-prep prep-cooking) (is-eq new-prep prep-tasting))
    ;; Tasting -> Served
    (and (is-eq old-prep prep-tasting) (is-eq new-prep prep-served))
    ;; Any prep -> Discontinued (by head chef only)
    (and (is-head-chef) (is-eq new-prep prep-discontinued))
  )
)

(define-private (increment-chef-count)
  (let ((current-count (var-get chef-count)))
    (var-set chef-count (+ current-count u1))
    current-count
  )
)

;; ==================== READ-ONLY FUNCTIONS ====================

(define-read-only (get-course (course-id uint))
  (map-get? courses { course-id: course-id })
)

(define-read-only (get-dish (dish-id uint))
  (map-get? dishes { dish-id: dish-id })
)

(define-read-only (get-chef (chef principal))
  (map-get? chefs { chef: chef })
)

(define-read-only (get-earnings (chef principal))
  (default-to u0 (get amount (map-get? earnings { chef: chef })))
)

(define-read-only (get-course-rating (course-id uint) (critic principal))
  (default-to false (get rated (map-get? course-ratings { course-id: course-id, critic: critic })))
)

(define-read-only (get-academy-info)
  {
    head-chef: head-chef,
    kitchen-closed: (var-get kitchen-closed),
    current-course-id: (var-get current-course-id),
    total-courses: (var-get total-courses),
    total-dishes: (var-get total-dishes),
    total-ingredients: (var-get total-ingredients),
    available-ingredients: (var-get available-ingredients),
    chef-count: (var-get chef-count)
  }
)

(define-read-only (is-kitchen-closed)
  (var-get kitchen-closed)
)

;; ==================== ADMIN FUNCTIONS ====================

(define-public (close-kitchen)
  (begin
    (asserts! (is-head-chef) err-head-chef-only)
    (var-set kitchen-closed true)
    (ok true)
  )
)

(define-public (open-kitchen)
  (begin
    (asserts! (is-head-chef) err-head-chef-only)
    (var-set kitchen-closed false)
    (ok true)
  )
)

(define-public (enroll-chef (chef principal) (culinary-style (string-ascii 32)))
  (begin
    (asserts! (is-head-chef) err-head-chef-only)
    (asserts! (not (is-kitchen-closed)) err-kitchen-closed)
    (asserts! (> (len culinary-style) u0) err-invalid-input)
    (asserts! (not (is-chef chef)) err-already-exists)
    
    (let ((index (increment-chef-count)))
      (map-set chefs
        { chef: chef }
        {
          culinary-style: culinary-style,
          enrolled-at: block-height,
          is-active: true,
          star-rating: u0
        }
      )
      (map-set chef-roster
        { index: index }
        { chef: chef }
      )
      (ok true)
    )
  )
)

(define-public (graduate-chef (chef principal))
  (begin
    (asserts! (is-head-chef) err-head-chef-only)
    (asserts! (not (is-kitchen-closed)) err-kitchen-closed)
    (asserts! (is-chef chef) err-not-found)
    (asserts! (not (is-eq chef head-chef)) err-unauthorized)
    
    (match (map-get? chefs { chef: chef })
      chef-data
      (begin
        (map-set chefs
          { chef: chef }
          (merge chef-data { is-active: false })
        )
        (ok true)
      )
      err-not-found
    )
  )
)

;; ==================== COURSE MANAGEMENT ====================

(define-public (design-course 
  (menu-name (string-ascii 64))
  (cuisine-notes (string-ascii 256))
  (ingredient-budget uint)
  (service-time uint)
  (sous-chef principal)
  (required-ratings uint)
)
  (begin
    (asserts! (is-head-chef) err-head-chef-only)
    (asserts! (not (is-kitchen-closed)) err-kitchen-closed)
    (asserts! (> (len menu-name) u0) err-invalid-input)
    (asserts! (> ingredient-budget u0) err-invalid-input)
    (asserts! (> service-time block-height) err-invalid-input)
    (asserts! (> required-ratings u0) err-invalid-input)
    (asserts! (>= (var-get available-ingredients) ingredient-budget) err-insufficient-ingredients)
    
    (let (
      (new-course-id (+ (var-get total-courses) u1))
    )
      (map-set courses
        { course-id: new-course-id }
        {
          menu-name: menu-name,
          cuisine-notes: cuisine-notes,
          ingredient-budget: ingredient-budget,
          service-time: service-time,
          preparation: prep-planning,
          sous-chef: sous-chef,
          finished-dishes: u0,
          total-dishes: u0,
          taste-ratings: u0,
          required-ratings: required-ratings,
          created-at: block-height
        }
      )
      
      (var-set total-courses new-course-id)
      (var-set total-ingredients (+ (var-get total-ingredients) ingredient-budget))
      (var-set available-ingredients (- (var-get available-ingredients) ingredient-budget))
      
      (ok new-course-id)
    )
  )
)

(define-public (update-course-preparation (course-id uint) (new-prep uint))
  (begin
    (asserts! (not (is-kitchen-closed)) err-kitchen-closed)
    (asserts! (<= new-prep prep-discontinued) err-invalid-input)
    
    (match (map-get? courses { course-id: course-id })
      course-data
      (begin
        (asserts! (is-sous-chef course-id tx-sender) err-unauthorized)
        (asserts! (not (is-eq (get preparation course-data) new-prep)) err-invalid-input)
        (asserts! (is-valid-prep-transition (get preparation course-data) new-prep) err-invalid-preparation)
        
        ;; Check ratings for service
        (if (is-eq new-prep prep-served)
          (asserts! (>= (get taste-ratings course-data) (get required-ratings course-data)) err-insufficient-ratings)
          true
        )
        
        (map-set courses
          { course-id: course-id }
          (merge course-data { preparation: new-prep })
        )
        
        ;; Set as current course if cooking
        (if (is-eq new-prep prep-cooking)
          (var-set current-course-id course-id)
          true
        )
        
        (ok true)
      )
      err-not-found
    )
  )
)

(define-public (rate-course (course-id uint))
  (begin
    (asserts! (not (is-kitchen-closed)) err-kitchen-closed)
    (asserts! (is-chef tx-sender) err-unauthorized)
    (asserts! (not (get-course-rating course-id tx-sender)) err-already-exists)
    
    (match (map-get? courses { course-id: course-id })
      course-data
      (begin
        (asserts! (is-eq (get preparation course-data) prep-tasting) err-invalid-preparation)
        
        (map-set course-ratings
          { course-id: course-id, critic: tx-sender }
          { rated: true }
        )
        
        (map-set courses
          { course-id: course-id }
          (merge course-data { 
            taste-ratings: (+ (get taste-ratings course-data) u1)
          })
        )
        
        ;; Reward stars
        (match (map-get? chefs { chef: tx-sender })
          chef-data
          (map-set chefs
            { chef: tx-sender }
            (merge chef-data { 
              star-rating: (+ (get star-rating chef-data) culinary-stars)
            })
          )
          false
        )
        
        (ok true)
      )
      err-not-found
    )
  )
)

;; ==================== DISH MANAGEMENT ====================

(define-public (create-dish
  (course-id uint)
  (recipe-details (string-ascii 256))
  (chef-assigned principal)
  (compensation uint)
)
  (begin
    (asserts! (not (is-kitchen-closed)) err-kitchen-closed)
    (asserts! (> (len recipe-details) u0) err-invalid-input)
    (asserts! (> compensation u0) err-invalid-input)
    
    (match (map-get? courses { course-id: course-id })
      course-data
      (begin
        (asserts! (is-sous-chef course-id tx-sender) err-unauthorized)
        (asserts! (is-eq (get preparation course-data) prep-cooking) err-course-not-cooking)
        
        (let (
          (new-dish-id (+ (var-get total-dishes) u1))
        )
          (map-set dishes
            { dish-id: new-dish-id }
            {
              course-id: course-id,
              recipe-details: recipe-details,
              chef-assigned: chef-assigned,
              compensation: compensation,
              prepared: false,
              plated-at: u0,
              created-at: block-height
            }
          )
          
          (map-set courses
            { course-id: course-id }
            (merge course-data { 
              total-dishes: (+ (get total-dishes course-data) u1)
            })
          )
          
          (var-set total-dishes new-dish-id)
          (ok new-dish-id)
        )
      )
      err-not-found
    )
  )
)

(define-public (finish-dish (dish-id uint))
  (begin
    (asserts! (not (is-kitchen-closed)) err-kitchen-closed)
    
    (match (map-get? dishes { dish-id: dish-id })
      dish-data
      (begin
        (asserts! (is-eq (get chef-assigned dish-data) tx-sender) err-unauthorized)
        (asserts! (not (get prepared dish-data)) err-dish-prepared)
        
        (match (map-get? courses { course-id: (get course-id dish-data) })
          course-data
          (begin
            (asserts! (is-eq (get preparation course-data) prep-cooking) err-course-not-cooking)
            
            ;; Mark dish as prepared
            (map-set dishes
              { dish-id: dish-id }
              (merge dish-data { 
                prepared: true,
                plated-at: block-height
              })
            )
            
            ;; Update course finished dishes count
            (map-set courses
              { course-id: (get course-id dish-data) }
              (merge course-data { 
                finished-dishes: (+ (get finished-dishes course-data) u1)
              })
            )
            
            ;; Add compensation to chef earnings
            (let (
              (current-earnings (get-earnings tx-sender))
              (new-earnings (+ current-earnings (get compensation dish-data)))
            )
              (map-set earnings
                { chef: tx-sender }
                { amount: new-earnings }
              )
            )
            
            ;; Reward stars
            (match (map-get? chefs { chef: tx-sender })
              chef-data
              (map-set chefs
                { chef: tx-sender }
                (merge chef-data { 
                  star-rating: (+ (get star-rating chef-data) culinary-stars)
                })
              )
              false
            )
            
            (ok true)
          )
          err-not-found
        )
      )
      err-not-found
    )
  )
)

;; ==================== FINANCIAL FUNCTIONS ====================

(define-public (stock-ingredients (amount uint))
  (begin
    (asserts! (not (is-kitchen-closed)) err-kitchen-closed)
    (asserts! (> amount u0) err-invalid-input)
    
    ;; Transfer STX to contract
    (match (stx-transfer? amount tx-sender (as-contract tx-sender))
      success
      (begin
        (var-set available-ingredients (+ (var-get available-ingredients) amount))
        (ok true)
      )
      error (err error)
    )
  )
)

(define-public (collect-earnings)
  (begin
    (asserts! (not (is-kitchen-closed)) err-kitchen-closed)
    
    (let (
      (chef-earnings (get-earnings tx-sender))
    )
      (asserts! (> chef-earnings u0) err-insufficient-ingredients)
      
      ;; Reset chef earnings
      (map-set earnings
        { chef: tx-sender }
        { amount: u0 }
      )
      
      ;; Transfer STX to chef
      (match (as-contract (stx-transfer? chef-earnings tx-sender tx-sender))
        success (ok true)
        error (err error)
      )
    )
  )
)

(define-public (emergency-recall-funds)
  (begin
    (asserts! (is-head-chef) err-head-chef-only)
    
    (let (
      (kitchen-vault (stx-get-balance (as-contract tx-sender)))
    )
      (asserts! (> kitchen-vault u0) err-insufficient-ingredients)
      
      (match (as-contract (stx-transfer? kitchen-vault tx-sender head-chef))
        success (ok true)
        error (err error)
      )
    )
  )
)

;; ==================== INITIALIZATION ====================

;; Initialize head chef as first chef
(map-set chefs
  { chef: head-chef }
  {
    culinary-style: "Master",
    enrolled-at: block-height,
    is-active: true,
    star-rating: u0
  }
)

(map-set chef-roster
  { index: u0 }
  { chef: head-chef }
)

(var-set chef-count u1)