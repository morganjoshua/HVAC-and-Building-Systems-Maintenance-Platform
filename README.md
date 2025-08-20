# HVAC and Building Systems Maintenance Platform

A comprehensive blockchain-based system for managing HVAC and building systems maintenance using Clarity smart contracts on the Stacks blockchain.

## Overview

This platform provides a complete solution for:
- **Equipment Management**: Track HVAC equipment lifecycle, specifications, and warranties
- **Preventive Maintenance**: Schedule and manage routine maintenance tasks
- **Technician Management**: Certifications, training records, and specializations
- **Performance Tracking**: Energy efficiency monitoring and optimization
- **Compliance Monitoring**: Regulatory compliance and indoor air quality tracking

## Smart Contracts

### 1. HVAC Equipment Contract (`hvac-equipment.clar`)
- Equipment registration and specifications
- Warranty and lifecycle tracking
- Installation and replacement history
- Equipment status and condition monitoring

### 2. Maintenance Scheduler Contract (`maintenance-scheduler.clar`)
- Preventive maintenance scheduling
- Task assignment and completion tracking
- Maintenance history and documentation
- Service interval management

### 3. Technician Management Contract (`technician-management.clar`)
- Technician registration and profiles
- Certification tracking and renewals
- Training records and specializations
- Performance ratings and availability

### 4. Performance Tracker Contract (`performance-tracker.clar`)
- Energy consumption monitoring
- Efficiency metrics and benchmarking
- Performance alerts and recommendations
- Cost analysis and reporting

### 5. Compliance Monitor Contract (`compliance-monitor.clar`)
- Regulatory compliance tracking
- Indoor air quality monitoring
- Safety inspections and certifications
- Audit trails and reporting

## Key Features

### Equipment Lifecycle Management
- Complete equipment inventory with specifications
- Warranty tracking and expiration alerts
- Maintenance cost tracking per equipment
- Predictive maintenance recommendations

### Intelligent Scheduling
- Automated preventive maintenance scheduling
- Technician availability and skill matching
- Priority-based task assignment
- Emergency service coordination

### Certification Management
- Technician certification tracking
- Training requirement management
- Skill-based job assignments
- Performance evaluation system

### Energy Optimization
- Real-time energy consumption tracking
- Efficiency benchmarking and reporting
- Cost optimization recommendations
- Environmental impact monitoring

### Regulatory Compliance
- Automated compliance checking
- Air quality monitoring and alerts
- Safety inspection scheduling
- Audit trail maintenance

## Data Structures

### Equipment
```clarity
{
  equipment-id: uint,
  equipment-type: (string-ascii 50),
  model: (string-ascii 100),
  serial-number: (string-ascii 50),
  installation-date: uint,
  warranty-expiry: uint,
  location: (string-ascii 100),
  status: (string-ascii 20),
  last-maintenance: uint,
  next-maintenance: uint,
  energy-rating: uint,
  owner: principal
}
