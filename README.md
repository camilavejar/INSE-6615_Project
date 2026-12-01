# INSE 6615 Project
The file policyWallet.sol is the solidity implementation of ... 

From the report, these are the requirements we are testing 
1. The primary signer has a maximum spending limit within a predetermined time. Ex: 24 hours 
2. If the spending value is more than a maximum predetermined amount, then we need a secondary signer
3. Transfers can only be done to trusted addresses 
4. Trusted addressed can only be added or removed with both signers approval
5. If the transaction is deemed ‘normal’ one signer is enough
   
For our testing purposes a normal transaction refers to a transaction that is under the maximum threshold, from a trusted address and within the time period limit.

| Test case number | Scenario | Expected Result |Actual Result|Documentation and screenshots|
| --- | --- | --- |---|---|
| 1 | Low-value transfer to a trusted address within the limit | Succeeds with primary only |Pass||
| 2 | Transfer exceeding the daily limit, Secondary approval not received | Reverts / Stays pending |Pass||
| 3 | Repeated small transfers exceeding the limit in total | Reverts once the limit is reached |Pass||
| 4 | Transfers just before and after the window reset | Succeeds |Pass||
| 5 | Transfer to an unapproved address | Reverts |Pass||
| 6 | High-value transfer without secondary approval | RReverts / stays pending |Pass||
| 7 | Transfer greater than maximum threshold with secondary approval | Succeeds |Pass||
| 8 | Policy update with primary key only | Reverts |Pass||
| 9 | Primary key adds the attacker's address to the allowlist list of trusted addresses |Reverts |Pass||
|10 | Secondary signer tries to transfer alone | Reverts |Pass||

Sequence to recreate testing:
