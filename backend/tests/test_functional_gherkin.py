"""pytest-bdd bindings for selected Gherkin scenarios (CI functional job)."""

from __future__ import annotations

from pathlib import Path

import pytest
from pytest_bdd import given, parsers, scenario, then, when

pytestmark = pytest.mark.usefixtures("client")

FEATURE_FILE = Path(__file__).resolve().parents[2] / "features" / "flight-test-data.feature"

# Only scenarios registered here run in CI; other features/*.feature files are not collected.


@scenario(str(FEATURE_FILE), "Create and list events")
def test_create_and_list_events():
    """Bound Gherkin scenario: primary events API flow."""


@given("an empty or populated event store")
def empty_or_populated_event_store(client):
    # Fresh SQLite session per test via conftest; list may be empty or from prior steps.
    client.get("/events/")


@when("the client creates an event via POST /events/")
def create_event_via_post(client, context):
    response = client.post(
        "/events/",
        json={"name": "Gherkin Functional Flight", "description": "CI functional scenario"},
    )
    assert response.status_code == 200
    context["created_event"] = response.json()


@then(parsers.parse('the API returns the event with import_status {status}'))
def api_returns_pending_import(context, status):
    event = context["created_event"]
    assert event["import_status"] == status
    assert event["name"] == "Gherkin Functional Flight"
    assert "id" in event


@then("GET /events/ includes the new event")
def get_events_includes_new(client, context):
    response = client.get("/events/")
    assert response.status_code == 200
    events = response.json()
    created_id = context["created_event"]["id"]
    assert any(e["id"] == created_id for e in events)


@pytest.fixture
def context():
    return {}