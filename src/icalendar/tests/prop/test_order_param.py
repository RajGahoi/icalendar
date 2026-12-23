from xml.etree.ElementTree import fromstring

import pytest

from icalendar import Event, vInt, vText
from icalendar.param import ORDER_LAST
from icalendar.prop import TypesFactory


def test_order_default_is_none():
    """ORDER is absent by default, meaning 'comes last'."""
    contact = vText("Dev")
    assert contact.ORDER is None


def test_order_round_trips_as_int():
    """Setting ORDER stores an int and reads back the same int."""
    contact = vText("Dev")
    contact.ORDER = 1
    assert contact.ORDER == 1
    assert isinstance(contact.ORDER, int)
    assert contact.params["ORDER"] == "1"


def test_order_delete_and_set_none():
    """Deleting ORDER or setting it to None removes the parameter."""
    contact = vText("Dev")
    contact.ORDER = 3
    assert contact.ORDER == 3
    del contact.ORDER
    assert contact.ORDER is None
    assert "ORDER" not in contact.params

    contact.ORDER = 4
    contact.ORDER = None
    assert contact.ORDER is None
    assert "ORDER" not in contact.params


@pytest.mark.parametrize("bad_value", [0, -1])
def test_order_rejects_non_positive_int(bad_value: int):
    """ORDER must be a positive integer (>= 1)."""
    contact = vText("Dev")
    with pytest.raises(ValueError, match="positive integer"):
        contact.ORDER = bad_value


@pytest.mark.parametrize("bad_type", ["1", True, 1.5])
def test_order_rejects_non_int(bad_type):
    """ORDER rejects non-int values such as strings, booleans, or floats."""
    contact = vText("Dev")
    with pytest.raises(TypeError, match="int or None"):
        contact.ORDER = bad_type


def test_order_last_constant_sorts_absent_after_ordered():
    """ORDER_LAST places properties without ORDER after all ordered properties."""
    c_absent = vText("Unordered")
    c_two = vText("Second")
    c_two.ORDER = 2
    c_one = vText("First")
    c_one.ORDER = 1

    ordered = sorted(
        [c_absent, c_two, c_one],
        key=lambda c: c.ORDER if c.ORDER is not None else ORDER_LAST,
    )
    assert [str(c) for c in ordered] == ["First", "Second", "Unordered"]
    assert ORDER_LAST == vInt.max


def test_order_parses_from_ical():
    """A CONTACT with ORDER set in a real .ics round-trips through from_ical."""
    ics = "BEGIN:VEVENT\r\nCONTACT;ORDER=2:Dev\r\nEND:VEVENT\r\n"
    event = Event.from_ical(ics)
    [contact] = event.contacts
    assert contact.ORDER == 2
    assert isinstance(contact.ORDER, int)


def test_order_jcal_and_xcal_round_trip():
    """ORDER parameter maps to vInt in TypesFactory and round-trips through jCal and xCal."""
    assert TypesFactory.instance().for_property("ORDER") is vInt

    contact = vText("Dev")
    contact.ORDER = 2
    jcal = contact.to_jcal("contact")
    restored_jcal = vText.from_jcal(jcal)
    assert restored_jcal.ORDER == 2

    event = Event()
    event.add("contact", contact)
    xcal_bytes = event.to_xcal()
    assert b"<order><integer>2</integer></order>" in xcal_bytes
    [restored_event] = Event.from_xcal(
        fromstring(xcal_bytes.decode("utf-8"))  # noqa: S314
    )
    [xcal_contact] = restored_event.contacts
    assert xcal_contact.ORDER == 2
