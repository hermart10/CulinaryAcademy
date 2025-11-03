# CulinaryAcademy 

A decentralized culinary training and recipe development platform built on the Stacks blockchain. Coordinate multi-course menus, manage chef teams, and develop dishes with transparent governance and star-rating systems.

## Overview

CulinaryAcademy enables head chefs to organize complex culinary courses while aspiring chefs collaborate on dish creation and earn compensation. The platform uses blockchain technology to ensure transparent ingredient allocation, fair earnings distribution, and democratic course ratings.

## Key Features

- **Multi-Course Management**: Design and execute multiple culinary courses simultaneously
- **Chef Governance**: Democratic rating system for course completion
- **Dish Tracking**: Create and compensate individual recipes
- **Star System**: Reputation-based chef ranking
- **Ingredient Management**: Transparent resource allocation and stocking
- **Milestone-Based Compensation**: Automatic payment upon dish completion

## Core Concepts

### Courses
Culinary programs organized into preparation phases:
- **Planning** (Prep 0): Menu design and resource allocation
- **Cooking** (Prep 1): Active dish creation phase
- **Tasting** (Prep 2): Review and rating period
- **Served** (Prep 3): Successfully completed
- **Discontinued** (Prep 4): Cancelled by head chef

### Dishes
Individual recipes within a course:
- Assigned to specific chefs
- Include compensation for completion
- Tracked with detailed recipe notes
- Contribute to chef star ratings

### Chefs
Registered culinary students with styles:
- Unique culinary specialty tags
- Star rating reputation system
- Rating rights on course completion
- Earnings balance tracking

## Smart Contract Functions

### Admin Functions (Head Chef Only)

**enroll-chef**
```clarity
(enroll-chef 'SP123... "Pastry Specialist")
```
Register a new chef with their culinary style.

**design-course**
```clarity
(design-course 
  "Modern French Tasting Menu" 
  "Five-course molecular gastronomy..." 
  u5000000 
  u1000 
  'SP123... 
  u3)
```
Create a new culinary course with ingredient allocation.

**close-kitchen / open-kitchen**
```clarity
(close-kitchen)
(open-kitchen)
```
Emergency controls for the entire academy system.

### Sous Chef Functions

**update-course-preparation**
```clarity
(update-course-preparation u1 u1)
```
Transition a course through its preparation lifecycle.

**create-dish**
```clarity
(create-dish u1 "Deconstructed apple tart with..." 'SP123... u100000)
```
Add a new dish to the course with assigned chef and compensation.

### Chef Functions

**finish-dish**
```clarity
(finish-dish u1)
```
Mark assigned dish as prepared to claim compensation.

**rate-course**
```clarity
(rate-course u1)
```
Vote to approve course completion (during tasting phase).

**collect-earnings**
```clarity
(collect-earnings)
```
Withdraw accumulated dish compensation.

### Financial Functions

**stock-ingredients**
```clarity
(stock-ingredients u1000000)
```
Deposit STX to fund ingredient budgets.

## Read-Only Functions

- `get-course`: Retrieve course details
- `get-dish`: View dish information
- `get-chef`: Check chef profile and star rating
- `get-earnings`: View accumulated compensation
- `get-course-rating`: Check if chef rated course
- `get-academy-info`: Overall academy statistics
- `is-kitchen-closed`: Check system status

## Course Lifecycle

```
PLANNING → (sous chef initiates) → COOKING
    ↓
(dishes created and finished)
    ↓
COOKING → (sous chef completes) → TASTING
    ↓
(chefs rate course)
    ↓
TASTING → (sufficient ratings) → SERVED
```

## Star System

Chefs earn star ratings through:
- **Finishing Dishes**: +10 stars per dish
- **Rating Courses**: +10 stars per rating

Star ratings build chef reputation within the culinary academy.

## Error Codes

| Code | Constant | Description |
|------|----------|-------------|
| u100 | err-head-chef-only | Action restricted to head chef |
| u101 | err-not-found | Requested resource doesn't exist |
| u102 | err-unauthorized | Insufficient permissions |
| u103 | err-invalid-input | Invalid parameter provided |
| u104 | err-insufficient-ingredients | Not enough available ingredients |
| u105 | err-already-exists | Resource already registered |
| u106 | err-invalid-preparation | Invalid preparation transition |
| u107 | err-course-not-cooking | Course not in cooking phase |
| u108 | err-dish-prepared | Dish already marked complete |
| u109 | err-insufficient-ratings | Not enough taste ratings |
| u110 | err-kitchen-closed | System is paused |

## Use Cases

### 1. Culinary Schools
- Train aspiring chefs
- Track recipe development
- Reward successful graduates

### 2. Restaurant Innovation
- Test new menu concepts
- Document signature dishes
- Coordinate kitchen teams

### 3. Food Competitions
- Organize cooking challenges
- Judge complex courses
- Allocate prize compensation

### 4. Recipe Publishing
- Develop cookbook content
- Validate recipe testing
- Compensate contributing chefs

### 5. Catering Services
- Plan multi-course events
- Track dish preparation
- Manage chef assignments

## Security Features

- **Role-Based Access Control**: Head chef, sous chef, and chef permissions
- **Democratic Governance**: 60% minimum rating threshold
- **Emergency Close**: Head chef can pause all operations
- **Transparent Accounting**: All ingredients and earnings on-chain
- **Immutable Records**: Dish recipes permanently recorded

## Constants & Configuration

```clarity
min-rating-percentage: 60%
culinary-stars: 10 points
max-recipe-length: 256 characters
```

## Example Workflow

1. **Setup Phase**
   ```clarity
   ;; Head chef enrolls students
   (enroll-chef 'SP1... "Saucier")
   (enroll-chef 'SP2... "Garde Manger")
   
   ;; Stock ingredients
   (stock-ingredients u10000000)
   ```

2. **Course Planning**
   ```clarity
   ;; Design new course
   (design-course 
     "Italian Classics" 
     "Traditional recipes reimagined..." 
     u5000000 
     u1005 
     'SP1... 
     u2)
   ```

3. **Cooking Phase**
   ```clarity
   ;; Sous chef starts course
   (update-course-preparation u1 u1)
   
   ;; Create dishes
   (create-dish u1 "Handmade tagliatelle with..." 'SP2... u50000)
   
   ;; Chefs finish dishes
   (finish-dish u1)
   ```

4. **Tasting Phase**
   ```clarity
   ;; Sous chef moves to tasting
   (update-course-preparation u1 u2)
   
   ;; Chefs rate course
   (rate-course u1)
   
   ;; Serve when rated
   (update-course-preparation u1 u3)
   ```

5. **Compensation**
   ```clarity
   ;; Chefs collect earnings
   (collect-earnings)
   ```

## Future Enhancements

- NFT certificates for master dishes
- Multi-sig sous chef controls
- DAO governance for academy decisions
- Integration with food safety oracles
- Recipe insurance pools
- Cross-chain chef profiles
- Video recipe attachments
