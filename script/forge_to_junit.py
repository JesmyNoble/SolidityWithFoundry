#!/usr/bin/env python3
import json
import re
import sys
import xml.etree.ElementTree as ET


def parse_duration(duration_str: str) -> float:
    seconds = 0.0
    units = {
        'h': 3600.0,
        'm': 60.0,
        's': 1.0,
        'ms': 1e-3,
        'µs': 1e-6,
        'ns': 1e-9,
    }
    for match in re.finditer(r'([0-9]+(?:\.[0-9]+)?)(h|ms|µs|ns|m|s)', duration_str):
        value = float(match.group(1))
        unit = match.group(2)
        seconds += value * units[unit]
    return seconds


def add_testcase(testsuite, test_name, result):
    testcase = ET.SubElement(testsuite, 'testcase')
    testcase.set('name', test_name)
    testcase.set('classname', result.get('kind', {}).get('Unit', {}).get('name', '') if isinstance(result.get('kind'), dict) else '')
    duration = result.get('duration')
    if isinstance(duration, str) and duration:
        testcase.set('time', f"{parse_duration(duration):.6f}")
    else:
        testcase.set('time', '0.000000')

    status = result.get('status')
    reason = result.get('reason')
    if status == 'Failure':
        failure = ET.SubElement(testcase, 'failure')
        failure.set('message', reason or 'Failure')
        failure.text = reason or ''
    elif status == 'Skipped':
        ET.SubElement(testcase, 'skipped')

    return testcase


def main():
    if len(sys.argv) != 2:
        print('Usage: python script/forge_to_junit.py <foundry-json-file>', file=sys.stderr)
        sys.exit(1)

    json_path = sys.argv[1]
    with open(json_path, 'r', encoding='utf-8') as f:
        data = json.load(f)

    root = ET.Element('testsuites')

    for suite_name, suite_data in data.items():
        if not isinstance(suite_data, dict) or 'test_results' not in suite_data:
            continue

        tests = suite_data.get('test_results', {})
        failures = sum(1 for result in tests.values() if result.get('status') == 'Failure')
        skipped = sum(1 for result in tests.values() if result.get('status') == 'Skipped')
        tests_count = len(tests)
        time = parse_duration(suite_data.get('duration', '0s') or '0s')

        testsuite = ET.SubElement(root, 'testsuite')
        testsuite.set('name', suite_name)
        testsuite.set('tests', str(tests_count))
        testsuite.set('failures', str(failures))
        testsuite.set('skipped', str(skipped))
        testsuite.set('time', f"{time:.6f}")

        for test_name, result in tests.items():
            add_testcase(testsuite, test_name, result)

    xml_bytes = ET.tostring(root, encoding='utf-8')
    sys.stdout.buffer.write(xml_bytes)


if __name__ == '__main__':
    main()
