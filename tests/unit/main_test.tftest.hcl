# Unit Tests for tf-atom-wafv2-rule-group-aws
#
# These tests use a mock AWS provider — no real AWS calls are made.
# Run with:         terraform test -test-directory=tests/unit
# Run verbose:      terraform test -test-directory=tests/unit -verbose
# Run specific:     terraform test -test-directory=tests/unit -run "creates_when_enabled"
#
# NOTE: assertions target plan-KNOWN values only (the tf-label id string,
# resource count, and input pass-throughs). Computed values such as the
# rule group arn/id are unknown under a mock provider, so they are not asserted.

mock_provider "aws" {}

variables {
  # tf-label context
  namespace = "eg"
  stage     = "test"
  name      = "thing"

  # module-specific required inputs
  scope    = "REGIONAL"
  capacity = 100

  description = "Unit test rule group"
  rules = [
    {
      name       = "block-bad-ips"
      priority   = 1
      action     = "block"
      ip_set_arn = "arn:aws:wafv2:us-east-1:123456789012:regional/ipset/bad-ips/00000000-0000-0000-0000-000000000000"
    }
  ]
}

# ---------------------------------------------------------------------------
# Test: module creates the rule group when enabled (default)
# ---------------------------------------------------------------------------
run "creates_when_enabled" {
  command = plan

  assert {
    condition     = output.enabled == true
    error_message = "Module should be enabled by default."
  }

  assert {
    condition     = length(aws_wafv2_rule_group.default) == 1
    error_message = "Exactly one aws_wafv2_rule_group should be planned when enabled."
  }

  assert {
    condition     = aws_wafv2_rule_group.default[0].name == "eg-test-thing"
    error_message = "Rule group name should equal the tf-label id 'eg-test-thing'."
  }

  assert {
    condition     = aws_wafv2_rule_group.default[0].scope == "REGIONAL"
    error_message = "Rule group scope should pass through the 'scope' input."
  }

  assert {
    condition     = aws_wafv2_rule_group.default[0].capacity == 100
    error_message = "Rule group capacity should pass through the 'capacity' input."
  }
}

# ---------------------------------------------------------------------------
# Test: module creates nothing when disabled
# ---------------------------------------------------------------------------
run "disabled_creates_nothing" {
  command = plan

  variables {
    enabled = false
  }

  assert {
    condition     = output.enabled == false
    error_message = "Module should report disabled when enabled = false."
  }

  assert {
    condition     = length(aws_wafv2_rule_group.default) == 0
    error_message = "No aws_wafv2_rule_group should be planned when disabled."
  }

  assert {
    condition     = output.id == ""
    error_message = "id output should be empty string when the module is disabled."
  }
}
