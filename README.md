# Government Contract Protest Services

Decentralized platform for managing government contract protests through their complete lifecycle - from initial filing to final resolution.

## The Problem This Solves

When companies lose government bids they believe were unfairly awarded, they need structured processes to review the decision, prepare formal protests, represent their case at hearings, and negotiate resolutions. This contract provides an immutable record of the entire protest process with proper access controls.

Contractors file protests by recording the contract number, issuing agency, and bid amount. The filing date is automatically captured using the blockchain height for tamper-proof timestamps. Each protest moves through distinct phases: bid review with merit scoring, preparation with evidence and legal arguments, hearing representation with multiple sessions supported, and finally negotiation toward resolution.

**Technical Design**

Five interconnected maps track different aspects: core protest data, bid review analysis, preparation materials, hearing records (supporting multiple hearings per protest via composite keys), and resolution negotiations. Only the original protester can update their protest data - this ensures companies maintain control over their own cases. Merit scores use 0-100 validation. Status fields progress naturally through the lifecycle: filed → prepared → hearing → negotiating → resolved.

The blockchain provides natural benefits here: timestamps that can't be backdated, records that can't be altered after the fact, and clear ownership attribution for each action taken.
