# RoboConnect: Decentralized Autonomous Robotics Services Marketplace

## Overview

RoboConnect is a comprehensive blockchain-based platform built on the Stacks blockchain that facilitates secure connections between customers seeking robotics services and autonomous robotics service providers across multiple industries. The platform enables trustless transactions, automated payments through escrow systems, transparent reputation management, and comprehensive service lifecycle tracking from booking to completion.

## Core Features

- **Decentralized Provider Onboarding**: Blockchain-verified credentials and registration system
- **Multi-Category Service Ecosystem**: Support for household, industrial, security, maintenance, and entertainment robotics applications
- **Trustless Escrow Infrastructure**: Automated fund distribution with secure payment handling
- **Bidirectional Reputation System**: Quality assurance through comprehensive rating mechanisms
- **Real-Time Service Management**: Complete lifecycle tracking with validation protocols
- **Transparent Governance**: Automated platform fee collection and administration

## Smart Contract Architecture

### Constants and Configuration

- **Platform Commission**: 2.5% marketplace commission (250 basis points)
- **Service Categories**: 5 predefined robotics service categories
- **Status Codes**: 6 booking lifecycle states
- **Error Handling**: 10 comprehensive error constants

### Service Categories

| Category | ID | Description |
|----------|----|-----------| 
| Household Automation | 100 | Home cleaning, organization, maintenance |
| Logistics & Delivery | 200 | Package delivery, transportation services |
| Security Monitoring | 300 | Surveillance, patrol, security systems |
| Maintenance & Repair | 400 | Equipment servicing, technical repairs |
| Entertainment | 500 | Performance, interaction, recreational services |

### Booking Status Lifecycle

1. **Awaiting Provider Acceptance** (10): Initial booking state
2. **Provider Acceptance Confirmed** (20): Provider has accepted the booking
3. **Service Execution In Progress** (30): Active service delivery
4. **Service Delivery Completed** (40): Successful completion
5. **Booking Cancelled** (50): Cancelled by user or provider
6. **Dispute Resolution Pending** (60): Under dispute resolution

## Core Functions

### Provider Management

#### `register-new-robotics-provider`
Register a new robotics service provider on the platform.

**Parameters:**
- `business-name` (string-ascii 50): Provider's business name
- `service-description` (string-ascii 200): Detailed service description

**Returns:** `(response bool uint)`

#### `update-provider-business-profile`
Update existing provider profile information.

**Parameters:**
- `updated-business-name` (string-ascii 50): New business name
- `updated-service-description` (string-ascii 200): Updated description
- `new-account-status` (bool): Active/inactive status

**Returns:** `(response bool uint)`

### Service Listing Management

#### `publish-new-service-listing`
Create a new service listing in the marketplace.

**Parameters:**
- `service-title` (string-ascii 100): Service listing title
- `service-description` (string-ascii 300): Comprehensive description
- `category-type` (uint): Service category identifier
- `hourly-rate-in-ustx` (uint): Hourly rate in microSTX

**Returns:** `(response uint uint)` - Returns new service ID on success

#### `modify-existing-service-listing`
Update an existing service listing.

**Parameters:**
- `service-identifier` (uint): Service ID to modify
- `updated-service-title` (string-ascii 100): New title
- `updated-service-description` (string-ascii 300): New description
- `updated-hourly-rate` (uint): New hourly rate
- `updated-availability-status` (bool): Availability status

**Returns:** `(response bool uint)`

### Booking Management

#### `create-new-service-booking`
Create a new booking for a robotics service.

**Parameters:**
- `target-service-id` (uint): Service to book
- `preferred-start-block` (uint): Desired start block
- `requested-duration-hours` (uint): Service duration in hours

**Returns:** `(response uint uint)` - Returns new booking ID on success

#### `accept-customer-booking-request`
Provider accepts a customer booking.

**Parameters:**
- `booking-identifier` (uint): Booking ID to accept

**Returns:** `(response bool uint)`

#### `initiate-service-execution`
Start service execution for an accepted booking.

**Parameters:**
- `booking-identifier` (uint): Booking ID to start

**Returns:** `(response bool uint)`

#### `finalize-service-completion`
Complete service delivery and release escrow funds.

**Parameters:**
- `booking-identifier` (uint): Booking ID to complete

**Returns:** `(response bool uint)`

#### `cancel-pending-booking`
Cancel a booking (available to customer or provider).

**Parameters:**
- `booking-identifier` (uint): Booking ID to cancel

**Returns:** `(response bool uint)`

### Rating System

#### `submit-service-experience-rating`
Submit rating for completed service.

**Parameters:**
- `booking-identifier` (uint): Completed booking ID
- `experience-rating-score` (uint): Rating score (1-5)
- `is-customer-providing-rating` (bool): True if customer rating, false if provider rating

**Returns:** `(response bool uint)`

### Administrative Functions

#### `withdraw-accumulated-platform-commission`
Withdraw platform commission (marketplace owner only).

**Parameters:**
- `withdrawal-amount` (uint): Amount to withdraw in microSTX

**Returns:** `(response bool uint)`

## Read-Only Functions

### Provider Queries

- `get-provider-account-profile`: Get provider profile information
- `calculate-provider-average-reputation-score`: Calculate provider's average rating
- `get-provider-total-published-services`: Get total services published by provider
- `verify-provider-registration-status`: Check if provider is registered

### Service Queries

- `get-service-listing-details`: Get detailed service information
- `calculate-service-average-customer-rating`: Calculate average service rating

### Booking Queries

- `get-booking-transaction-information`: Get comprehensive booking details
- `get-booking-escrow-vault-amount`: Check escrow amount for booking

### Platform Analytics

- `get-current-platform-commission-balance`: Current commission balance
- `get-comprehensive-platform-analytics`: Overall platform statistics

## Data Structures

### Provider Profile
```clarity
{
  provider-business-name: (string-ascii 50),
  detailed-service-description: (string-ascii 200),
  account-active-status: bool,
  lifetime-earnings-in-ustx: uint,
  total-services-published: uint,
  aggregated-reputation-points: uint,
  completed-customer-reviews: uint,
  blockchain-registration-height: uint
}
```

### Service Listing
```clarity
{
  service-provider-address: principal,
  service-listing-title: (string-ascii 100),
  comprehensive-service-description: (string-ascii 300),
  robotics-service-category: uint,
  hourly-service-rate-ustx: uint,
  service-availability-status: bool,
  listing-creation-block-height: uint,
  successful-booking-completions: uint,
  total-rating-score-accumulation: uint,
  customer-review-submissions: uint
}
```

### Booking Record
```clarity
{
  referenced-service-identifier: uint,
  booking-customer-address: principal,
  assigned-provider-address: principal,
  service-commencement-block: uint,
  requested-service-duration-hours: uint,
  calculated-total-payment-ustx: uint,
  calculated-platform-fee-ustx: uint,
  booking-lifecycle-status: uint,
  booking-creation-block-height: uint,
  service-completion-block-height: (optional uint),
  customer-satisfaction-rating: (optional uint),
  provider-experience-rating: (optional uint)
}
```

## Error Codes

| Code | Constant | Description |
|------|----------|-------------|
| 4000 | ERR-INVALID-PARAMETERS | Invalid input parameters |
| 4001 | ERR-UNAUTHORIZED-ACCESS | Unauthorized access attempt |
| 4002 | ERR-PROVIDER-ALREADY-EXISTS | Provider already registered |
| 4003 | ERR-INSUFFICIENT-FUNDS | Insufficient funds for operation |
| 4004 | ERR-RESOURCE-NOT-FOUND | Requested resource not found |
| 4005 | ERR-SERVICE-UNAVAILABLE | Service is not available |
| 4006 | ERR-BOOKING-NOT-ACTIVE | Booking is not in active state |
| 4007 | ERR-INVALID-STATE-TRANSITION | Invalid status transition |
| 4008 | ERR-OPERATION-ALREADY-COMPLETED | Operation already completed |
| 4009 | ERR-RATING-OUT-OF-BOUNDS | Rating must be between 1-5 |

## Security Features

- **Escrow System**: Funds are held in escrow until service completion
- **Access Control**: Function-level authorization checks
- **State Validation**: Comprehensive state transition validation
- **Input Validation**: Thorough parameter validation
- **Reentrancy Protection**: Safe fund transfer patterns

## Usage Examples

### Register as a Provider
```clarity
(contract-call? .roboconnect register-new-robotics-provider "TechBot Services" "Professional robotics maintenance and repair services")
```

### Create a Service Listing
```clarity
(contract-call? .roboconnect publish-new-service-listing 
  "Home Cleaning Robot" 
  "Automated vacuum and mopping service for residential properties"
  u100  ; household-automation-services
  u50000)  ; 0.05 STX per hour
```

### Book a Service
```clarity
(contract-call? .roboconnect create-new-service-booking 
  u1001  ; service-id
  u150000  ; start-block
  u4)  ; 4 hours duration
```

## Installation and Deployment

1. Ensure you have Clarinet installed for local development
2. Clone the repository and navigate to the project directory
3. Deploy to Stacks testnet or mainnet using Clarinet or Stacks CLI
4. Initialize the contract by setting the marketplace owner address