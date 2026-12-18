---
name: tdd-and-automated-tests
description: This skill provides you with the exact guidelines that you must follow when performing TDD or even when writing automated tests after the fact. These tests must be focused solely on clearly conveying their INPUT, SUT (Subject Under Test), and the Assertion that compares the EXPECTED_OUTPUT and the ACTUAL_OUTPUT.
---

# Essential format of the Test Data

The Test Data is the sole place where the INPUT and the EXPECTED_OUTPUT must be specified, and ideally fed in a parametrized manner to the Test Body.

# Essential format of the Test Function

The Test Function defines the SUT and feeds the paramterized INPUT to it, thus producing an ACTUAL_OUTPUT. This ACTUAL_OUTPUT is then compared with the EXPECTED_OUTPUT to produce the final Test Result.

# Example of a `correctly-formatted` Test for 'adding 2 numbers'.

## Pseudocode
import add_2_numbers

test_data = [
  {test_id = 1, INPUT__num1 = 2, INPUT__num2 = 3, EXPECTED_OUTPUT == 5},
  {test_id = 2, INPUT__num1 = 1, INPUT__num2 = 7, EXPECTED_OUTPUT == 8},
  {test_id = 3, INPUT__num1 = 1, INPUT__num2 = 1, EXPECTED_OUTPUT == 3}
]

// Note: test_id 3 is deliberately incorrect, to better convey the Test Result.

@feed test_data
test_func(INPUT__num1, INPUT__num2, EXPECTED_OUTPUT) {
  SUT = add_2_numbers

  ACTUAL = SUT(INPUT__num1, INPUT__num2)

  assert(EXPECTED_OUTPUT, ACTUAL)
}

## Test Result
2/3 Tests passed

test_id 3 failed; EXPECTED_OUTPUT 3, Received 2

# Actual Testing Framework to be used based on the language / stack of the SUT.

1. For bash shell scripts, use bats-core (https://github.com/bats-core/bats-core)
