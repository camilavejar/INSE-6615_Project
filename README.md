# INSE 6615 Project
The file policyWallet.sol is the solidity implementation of ... 

From the report, these are the requirements we are testing 
1. The primary signer has a maximum spending limit within a predetermined time. Ex: 24 hours 
2. If the spending value is more than a maximum predetermined amount, then we need a secondary signer
3. Transfers can only be done to trusted addresses 
4. Trusted addressed can only be added or removed with both signers approval
5. If the transaction is deemed ‘normal’ one signer is enough
   
For our testing purposes a normal transaction refers to a transaction that is under the maximum threshold, from a trusted address and within the time period limit.

| Test case number | Scenario | Expected Result |Actual Result|
| --- | --- | --- |---|
| Row 1, Cell 1 | Row 1, Cell 2 | Row 1, Cell 3 ||
| Row 2, Cell 1 | Row 2, Cell 2 | Row 2, Cell 3 ||

Sequence to recreate testing:
