# Architecture tests. The OCI provider is MOCKED: no tenancy, no credentials,
# no live resources. Plan runs verify literal settings via module test
# surfaces; an apply run against the mock verifies cross-resource wiring.

mock_provider "oci" {}

variables {
  compartment_ocid       = "ocid1.compartment.oc1..tftest"
  alert_email            = "alerts@example.com"
  notifier_function_ocid = "ocid1.fnfunc.oc1..tftest"
  budget_amount          = 1000
}

run "budget_has_two_alert_rules" {
  command = plan

  assert {
    condition     = module.budget.test_surface.amount == 1000
    error_message = "budget amount must match the configured variable"
  }

  assert {
    condition     = module.budget.test_surface.reset_period == "MONTHLY"
    error_message = "budget must reset monthly"
  }

  assert {
    condition     = module.budget.test_surface.actual_threshold == 80
    error_message = "actual alert rule must default to 80 percent"
  }

  assert {
    condition     = module.budget.test_surface.forecast_type == "FORECAST"
    error_message = "forecast alert rule must be of type FORECAST"
  }

  assert {
    condition     = module.budget.test_surface.threshold_type == "PERCENTAGE"
    error_message = "alert rules must use percentage thresholds"
  }
}

run "topic_and_email_subscription" {
  command = plan

  assert {
    condition     = module.notifications.test_surface.topic_name == "budget-guardrail-alerts"
    error_message = "topic name must be the guardrail topic"
  }

  assert {
    condition     = module.notifications.test_surface.protocol == "EMAIL"
    error_message = "subscription protocol must be EMAIL"
  }

  assert {
    condition     = module.notifications.test_surface.endpoint == "alerts@example.com"
    error_message = "subscription endpoint must be the configured email"
  }
}

run "events_rule_matches_budget_triggers" {
  command = plan

  assert {
    condition     = module.events.test_surface.enabled == true
    error_message = "events rule must be enabled by default"
  }

  assert {
    condition     = strcontains(module.events.test_surface.condition, "createalertruletrigger")
    error_message = "rule condition must match budget alert-rule trigger events"
  }

  assert {
    condition     = module.events.test_surface.action_type == "FAAS"
    error_message = "rule action must invoke a function (FAAS)"
  }
}

run "guardrails" {
  command = plan

  assert {
    condition     = module.budget.test_surface.actual_threshold <= module.budget.test_surface.forecast_threshold
    error_message = "actual threshold must fire before or at the forecast threshold"
  }
}

run "wiring_apply" {
  command = apply

  assert {
    condition     = module.budget.test_surface.actual_recipients == module.notifications.test_surface.topic_id
    error_message = "actual alert rule must notify the guardrail topic"
  }

  assert {
    condition     = module.budget.test_surface.forecast_recipients == module.notifications.test_surface.topic_id
    error_message = "forecast alert rule must notify the guardrail topic"
  }

  assert {
    condition     = module.notifications.test_surface.subscription_target == module.notifications.test_surface.topic_id
    error_message = "subscription must attach to the guardrail topic"
  }

  assert {
    condition     = module.events.test_surface.function_target == "ocid1.fnfunc.oc1..tftest"
    error_message = "events rule must target the configured notifier function"
  }
}
