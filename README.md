# INSE 6615 Project
The file policyWallet.sol is the solidity implementation of the smart contract with policy based authorizations. 

From the report, these are the requirements we are testing 
1. The primary signer has a maximum spending limit within a predetermined time. Ex: 24 hours 
2. If the spending value is more than a maximum predetermined amount, then we need a secondary signer
3. Transfers can only be done to trusted addresses 
4. Trusted addressed can only be added or removed with both signers approval
5. If the transaction is deemed ‘normal’ one signer is enough
   
For our testing purposes a normal transaction refers to a transaction that is under the maximum threshold, from a trusted address and within the time period limit.

| Test case number | Scenario | Expected Result |Actual Result|
| --- | --- | --- |---|
| 1 | Low-value transfer to a trusted address within the limit | Succeeds with primary only |Pass|
| 2 | Transfer exceeding the daily limit, Secondary approval not received | Transaction is pending |Pass|
| 3 | Repeated small transfers exceeding the limit in total | Transaction is pending |Pass|
| 4 | Transfers just before and after the window reset | Succeeds |Pass|
| 5 | Transfer to an unapproved address | Transaction is pending |Pass|
| 6 | High-value transfer without secondary approval | Transaction is pending |Pass|
| 7 | Transfer greater than maximum threshold with secondary approval | Succeeds |Pass|
| 8 | Primary signer is compromised and tries to update the maximum threshold by both proposing and confirming| Reverts |Pass|
| 9 | Primary signer is compromised and tries to  propose and confirm an attacker address to add to allowlist list of trusted addresses |Reverts |Pass|
|10 | Secondary signer tries to transfer alone | Reverts |Pass|

**Setup and Sequence to recreate testing (With Actual results):** 
---
  Since the smart contract is not deployed on the network, we use Remix's test space to test the functionalities of the smart contract.
  This also means that these steps must be done every time test deploy it. If the smart contract was deployed, the setup part would be done once.

  Also dailyLimit is set to work in the time frame of 5 minutes for testing purposes.

**INITIAL SETUP:**

  Make sure accoount 1 is selected in the dropdown and deploy with:                                                   
  - _secondarySigner: Account 2's address                                     
  - _dailyLimit: 500000000000000000 (0.5 ETH)
  - _highValueThreshold: 200000000000000000 (0.2 ETH)
<img width="341" height="356" alt="image" src="https://github.com/user-attachments/assets/95c8ac4a-2d71-4d98-a10a-9b6becb752ab" />


  Now once the contract is deployed, make sure that it has funds by adding ether from the first account like so:
  <img width="358" height="629" alt="image" src="https://github.com/user-attachments/assets/51a4ae77-5c02-4d81-903f-a1f5fe4cfb62" />

  
  Make sure to set the value back to zero after making the transaction 
  
  Screenshot of the smart contract deployed and funds added: <img width="2070" height="258" alt="image" src="https://github.com/user-attachments/assets/0d6fa2a2-aea9-464c-be82-3fee5c5a9fd2" />

  Now we add a trusted address to allowlist:
  - Account 1 (Which is primary signer since it deployed the smart contract) → proposeAllowlistAdd(Account3 address)
  - Account 2 (Which is the secondary signer, as it was set up when deployed) → confirmAllowlistAdd(Account3 address)

Screenshot of added address of account 3 to allowlist: <img width="2060" height="222" alt="image" src="https://github.com/user-attachments/assets/c2a64c61-c875-4976-802d-92ae7f820073" />

  
  We are now ready to go through the test cases. We will go over the steps that flow more naturally and so we will not go in chronological order of the test cases.
  
  **Test Case 8 Policy update with primary key only:**
  1. Account 1 → proposeLimitChange(1000000000000000000) → Success
  <img width="2034" height="124" alt="image" src="https://github.com/user-attachments/assets/3266f69c-a4c0-4d54-847d-f3b274d11b37" />

  2. Account 1 → confirmLimitChange(1000000000000000000) → Reverts
<img width="2042" height="324" alt="image" src="https://github.com/user-attachments/assets/ab10ba25-663f-4a56-847d-ec20ff1c89d5" />


  **Test Case 9 — Primary adds attacker address to allowlist:**
  1. Account 1 → proposeAllowlistAdd(Account4) → Success
   <img width="2054" height="138" alt="image" src="https://github.com/user-attachments/assets/8517d119-5dfa-40e4-b6d6-dd9a4d47776e" />

  2. Account 1 → confirmAllowlistAdd(Account4) → Reverts
<img width="2018" height="312" alt="image" src="https://github.com/user-attachments/assets/ec252577-e501-4d00-a13d-67f20209905c" />

  **Test Case 1 — Normal transaction: Low-value transfer to a trusted address within the limit:**
  1. Account 1 → submitTransaction(Account3, 100000000000000000) → TransactionExecuted
<img width="2018" height="118" alt="image" src="https://github.com/user-attachments/assets/30ce3727-f40b-46c3-a2ed-23c8ccd14ac5" />
<img width="1970" height="430" alt="image" src="https://github.com/user-attachments/assets/a9acc374-bd13-4097-9386-a2852c409764" />

<img width="674" height="142" alt="image" src="https://github.com/user-attachments/assets/aa260828-cc93-4bd5-b95d-d9531626173c" />


  **Test Case 6 — High-value transfer without secondary approval:**
1. Account 1 → submitTransaction(Account3, 300000000000000000) → Success and TransactionPending with index txId = 0 because amount is greater than 0.2 max threshold
<img width="2050" height="122" alt="image" src="https://github.com/user-attachments/assets/26228814-fda7-4d68-ad79-14b4836761c8" />
<img width="2042" height="438" alt="image" src="https://github.com/user-attachments/assets/c0333ea6-5751-4414-a6fb-e8b83bdb1631" />

  **Test Case 7 — Transfer greater than maximum threshold with secondary approval:**
  1. Account 2 → approveTransaction(0) → TransactionApproved and TransactionExecuted
<img width="2058" height="126" alt="image" src="https://github.com/user-attachments/assets/4620014a-5db5-4c26-977c-aee7571d010f" />
<img width="2000" height="632" alt="image" src="https://github.com/user-attachments/assets/eb491c55-50ef-4e89-813e-72cafd1766f9" />
<img width="646" height="98" alt="image" src="https://github.com/user-attachments/assets/aab8cce3-f28d-4b63-84bd-39b34094ce63" />

  **Test Case 2 — Transfer exceeding the daily limit, Secondary approval not received**
  1. Account 1 → submitTransaction(Account3, 400000000000000000) → TransactionPending with index txId = 1 because amount exceeds daily limit of 0.5 
<img width="2042" height="130" alt="image" src="https://github.com/user-attachments/assets/09c9cf0f-9239-4bae-a139-dae6f1f03ffc" />
<img width="1966" height="440" alt="image" src="https://github.com/user-attachments/assets/e803698b-6d3f-46a7-b4a6-8b9aa6c7e191" />

  **Test Case 5 — Transfer to unapproved address:**
  1. Account 1 → submitTransaction(Account4, 50000000000000000) → TransactionPending with index txId = 2 because Account 4 not in allowlisted
<img width="2040" height="132" alt="image" src="https://github.com/user-attachments/assets/330a557f-1b32-48d0-944d-675e35c16302" />
<img width="2064" height="428" alt="image" src="https://github.com/user-attachments/assets/358ca124-9562-4d73-9e7e-5c3be2f52b86" />

  **Test Case 3 — Repeated small transfers exceeding the limit in total:**
  1. Account 1 → submitTransaction(Account3, 50000000000000000) → TransactionExecuted (repeat until reach max daily limit)
     <img width="2054" height="596" alt="image" src="https://github.com/user-attachments/assets/ba1268c9-25b8-4eae-8e8c-36fb23ca3583" />

     Call spentToday to make sure you are at the right amount:
     <img width="2086" height="682" alt="image" src="https://github.com/user-attachments/assets/c7f5e714-e900-4b95-851f-cf7a94b72956" />

  2. Account 1 → submitTransaction(Account3, 50000000000000000) → TransactionPending with index txId = 3 because daily limit has been passed
<img width="2032" height="98" alt="image" src="https://github.com/user-attachments/assets/1beed650-6642-4063-88a9-fc1f80d39c20" />
<img width="1996" height="424" alt="image" src="https://github.com/user-attachments/assets/594f7a75-1505-4478-9b12-5c446fc6ef0b" />

  **Test Case 4 — Transfers just before and after the window reset:**
  1. Wait 5 minutes (time frame for testing purposes)
  2. Account 1 → submitTransaction(Account3, 100000000000000000) → TransactionExecuted (No longer pending since we entered a new time window) and calling spentToday gives 0.1 and not 0.5 like what was there in the previous step.
  <img width="2002" height="98" alt="image" src="https://github.com/user-attachments/assets/8b34b238-7fde-428f-bfd2-15196c289741" />
  <img width="2052" height="406" alt="image" src="https://github.com/user-attachments/assets/47dc0146-a890-44f0-8213-c70a3cdd0341" />
  <img width="2050" height="722" alt="image" src="https://github.com/user-attachments/assets/f4e1381d-740d-41e3-a6f0-c19d4f62eec9" />





