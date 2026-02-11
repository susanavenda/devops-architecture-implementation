# Angular Hybrid Application

A hybrid Angular application demonstrating the migration path from AngularJS (Angular 1.x) to modern Angular (Angular 8+). Showcases techniques for running both frameworks side-by-side and gradually migrating components.

## Overview

This application demonstrates a practical approach to migrating legacy AngularJS applications to modern Angular. It provides a working example of running AngularJS and Angular components together, enabling incremental migration strategies.

## Features

- Hybrid architecture (AngularJS and Angular running simultaneously)
- Incremental migration strategy
- TypeScript integration
- Webpack 5 build configuration
- Component compatibility between frameworks

## Tech Stack

- **Frameworks:** AngularJS 1.8.3, Angular 8+
- **Language:** TypeScript 5.7
- **Build Tool:** Webpack 5
- **Runtime:** Node.js >=20.0.0, npm >=10.0.0

## Getting Started

### Prerequisites

- Node.js >=20.0.0
- npm >=10.0.0

### Installation

```bash
git clone https://github.com/susanavenda/angular-hybrid-app.git
cd angular-hybrid-app
npm install
npm start
```

Access the application at `http://localhost:8080`

### Build

```bash
npm run build
```

## Project Structure

```
angular-hybrid-app/
├── src/app/            # Application source code
├── infrastructure/     # Infrastructure as Code
├── .github/workflows/  # CI/CD workflows
├── webpack.config.js
├── tsconfig.json
└── package.json
```

## Migration Strategy

1. Bootstrap both frameworks simultaneously
2. Create shared services accessible from both
3. Wrap Angular components for use in AngularJS
4. Incrementally replace AngularJS components
5. Gradually migrate routing to Angular Router

## License

Private and proprietary.

## Author

**Susana Venda**
- GitHub: [@susanavenda](https://github.com/susanavenda)
