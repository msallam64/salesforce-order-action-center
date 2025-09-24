# Salesforce Order Action Center ⚡

A reusable **LWC + Apex component** that gives customers a **360° view of their orders** inside Experience Cloud.

### Features
- 📊 **Order Status Breakdown** with colored icons
- 🛠️ **Orders Requiring Action** cards with urgency highlights
- 📑 **Paginated Orders List** with custom datatable
- 🎨 **Custom Status Badges** (color-coded by order stage)
- 📅 **Date Filtering** with start/end ranges
- ✅ Includes **Apex Test Class** for >85% coverage

### Technology
- **Apex Controller** for querying & pagination
- **LWC Parent** for UI orchestration
- **Custom Lightning Datatable** with custom type (`customStatus`)
- **CSS Styling** for tiles, icons, and statuses

### Screenshots


### Deployment
1. Clone the repo
2. Deploy using `sfdx force:source:deploy -p force-app`
3. Add the component to an **Experience Cloud page**

---

