# Music Rights Management

A Clarity smart contract for managing music royalties and licensing. This project implements comprehensive tracking of music catalog, usage statistics across platforms, and automated royalty distribution for music rights management companies.

## What This Does

* **Catalog Management**: Register tracks with artist info, rights holders, and royalty rates
* **Usage Tracking**: Record play counts and revenue across different streaming platforms
* **License Administration**: Create and manage licensing agreements with fees and duration
* **Payment Distribution**: Calculate and distribute royalties based on predefined splits

## Technical Implementation

The contract uses Clarity maps for efficient data storage with composite keys for platform-specific usage tracking. Implements proper principal validation and uses stacks-block-height for timestamping. The royalty calculation system handles percentage-based splits between artists and rights holders automatically.
