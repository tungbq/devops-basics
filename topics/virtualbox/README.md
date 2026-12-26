## 1. What is VirtualBox?

### Overview

- VirtualBox is an open-source virtualization software developed by Oracle. It allows users to run multiple operating systems simultaneously on a single machine by creating virtual machines (VMs). It's widely used for testing, development, and learning purposes.

### Official Website of VirtualBox

- https://www.virtualbox.org/

### Official Documentation of VirtualBox

- https://www.virtualbox.org/wiki/Documentation

---

### How it fits together

A hypervisor runs whole guest operating systems on your computer.

```mermaid
flowchart TB
  H[Host hardware] --> O[Host OS] --> V[VirtualBox hypervisor]
  V --> G1[Guest VM 1]
  V --> G2[Guest VM 2]
  G1 --- N[Virtual network: NAT, bridged, host-only]
  G1 --- S[(Snapshots)]
```

## 2. Prerequisites

- Familiarity with operating systems (Linux/Windows/macOS).
- Understanding of virtualization concepts and networking basics.

---

## 3. Installation

### How to Install VirtualBox?

1. **Download** VirtualBox from the official website:  
   https://www.virtualbox.org/wiki/Downloads

2. **Select OS Package** (Windows, macOS, Linux distributions).

3. **Install** the downloaded package by following the installer steps for your operating system.

4. **Optional**: Install the VirtualBox Extension Pack for additional features like USB 3.0 support and RDP access:
   - https://www.virtualbox.org/wiki/Downloads

---

## 4. Basics of VirtualBox

### VirtualBox Getting Started

- Official Beginner’s Guide:  
  https://www.virtualbox.org/manual/ch01.html

### VirtualBox Hands-On

- See: [basic setup and usage](./basics/)

---

## 5. More...

### VirtualBox Cheatsheet

- N/A

### Recommended Books

- N/A
