# Merit Vesting

A smart contract for managing behavior-gated STX token vesting on the Stacks blockchain.

## What is Merit Vesting?

Merit Vesting allows project owners to lock STX tokens for beneficiaries over a defined period. Optional behavior validation ensures recipients meet performance criteria before claiming tokens.

## Key Capabilities

✅ **Time-Locked Releases** - Schedule STX distribution with configurable durations  
✅ **Behavior Validation** - Integrate external approval hooks for merit-based claims  
✅ **Transparent Tracking** - Monitor claimed vs. total amounts per beneficiary  
✅ **Owner Control** - Full administrative control over vesting schedules  

## API Reference

### Create Vesting Schedule
```clarity
(create-vesting beneficiary amount duration)
