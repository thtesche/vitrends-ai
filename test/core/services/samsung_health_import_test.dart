import 'package:flutter_test/flutter_test.dart';
import 'package:health/health.dart';
import 'package:vitrends_ai/core/services/samsung_health_import_service.dart';

// Fixtures: first data rows of a real Samsung Health export
// (samsunghealth_thtesche_20261219063142), header on line index 1.
const _sleepCsv = [
  'com.samsung.shealth.sleep,7014003,12',
  'total_sleep_time_weight,original_efficiency,mental_recovery,wake_score,factor_01,factor_02,factor_03,factor_04,factor_05,factor_06,factor_07,factor_08,factor_09,factor_10,deep_score,integrated_id,latency_weight,has_sleep_data,bedtime_detection_delay,sleep_efficiency_with_latency,wakeup_time_detection_delay,total_rem_duration,combined_id,nap_score,sleep_type,sleep_latency,data_version,latency_score,deep_weight,rem_weight,physical_recovery,original_wake_up_time,movement_awakening,is_integrated,original_bed_time,goal_bed_time,quality,extra_data,wake_weight,rem_score,goal_wake_up_time,edit_original_start_time,sleep_cycle,total_light_duration,efficiency,sleep_score,sleep_duration,edit_original_end_time,stage_analyzed_type,total_sleep_time_score,com.samsung.health.sleep.create_sh_ver,com.samsung.health.sleep.start_time,com.samsung.health.sleep.custom,com.samsung.health.sleep.modify_sh_ver,com.samsung.health.sleep.update_time,com.samsung.health.sleep.create_time,com.samsung.health.sleep.client_data_id,com.samsung.health.sleep.client_data_ver,com.samsung.health.sleep.time_offset,com.samsung.health.sleep.deviceuuid,com.samsung.health.sleep.comment,com.samsung.health.sleep.pkg_name,com.samsung.health.sleep.end_time,com.samsung.health.sleep.datauuid',
  ',,63.0,,49,70,8,7,28,382,158,2,16,0,,,,0,,,,,,,-1,,6,,,,69.0,,17.0,,,,,057e4799-0515-4c36-9ffa-777fffe78bf9.extra_data.json,,,,,4,,92.0,56,382,,,,,2023-11-29 21:19:00.000,,,2023-11-30 03:42:05.170,2023-11-30 03:41:58.209,,,UTC+0100,ggFAx5meYC,,com.sec.android.app.shealth,2023-11-30 03:41:00.000,057e4799-0515-4c36-9ffa-777fffe78bf9,',
  ',,84.0,,35,88,0,1,26,418,50,0,18,0,,,,0,,,,,,,-1,,6,,,,91.0,2023-12-01 03:30:00.000,11.0,,2023-11-30 20:16:00.000,,,f648bba5-46c1-4049-a21b-2e4e5c4e90a5.extra_data.json,,,,,3,,93.0,63,418,,,,,2023-11-30 20:16:00.000,,,2023-12-01 03:50:42.556,2023-12-01 03:50:36.207,,,UTC+0100,ggFAx5meYC,,com.sec.android.app.shealth,2023-12-01 03:14:00.000,f648bba5-46c1-4049-a21b-2e4e5c4e90a5,',
  ',,61.0,,30,84,0,9,42,392,81,2,31,0,,,,0,,,,,,,-1,,6,,,,75.0,2023-12-02 05:54:00.000,19.0,,2023-12-01 23:10:00.000,,,a092bf28-1bce-4f0a-ae38-b9d36cc1fe0e.extra_data.json,,,,,4,,89.0,58,392,,,,,2023-12-01 23:10:00.000,,,2023-12-02 05:55:01.636,2023-12-02 05:54:54.293,,,UTC+0100,ggFAx5meYC,,com.sec.android.app.shealth,2023-12-02 05:42:00.000,a092bf28-1bce-4f0a-ae38-b9d36cc1fe0e,',
];

const _stageCsv = [
  'com.samsung.health.sleep_stage,7014003,7',
  'create_sh_ver,start_time,sleep_id,custom,modify_sh_ver,update_time,create_time,stage,time_offset,deviceuuid,pkg_name,end_time,datauuid',
  ',2023-11-29 21:19:00.000,057e4799-0515-4c36-9ffa-777fffe78bf9,,,2023-11-30 03:42:04.885,2023-11-30 03:42:04.885,40002,UTC+0100,AdY5LvqzUA,com.sec.android.app.shealth,2023-11-29 21:43:00.000,1fd69e50-93a6-44e7-bdca-18f9fce34e4d,',
  ',2023-11-29 21:43:00.000,057e4799-0515-4c36-9ffa-777fffe78bf9,,,2023-11-30 03:42:04.885,2023-11-30 03:42:04.885,40003,UTC+0100,AdY5LvqzUA,com.sec.android.app.shealth,2023-11-29 22:22:00.000,d55d9c10-6e95-461f-9ab9-e399d9e0d8be,',
  ',2023-11-29 22:22:00.000,057e4799-0515-4c36-9ffa-777fffe78bf9,,,2023-11-30 03:42:04.885,2023-11-30 03:42:04.885,40002,UTC+0100,AdY5LvqzUA,com.sec.android.app.shealth,2023-11-29 22:24:00.000,79d33935-506b-470a-b095-c6b4ba6cdd0a,',
  ',2023-11-29 22:24:00.000,057e4799-0515-4c36-9ffa-777fffe78bf9,,,2023-11-30 03:42:04.885,2023-11-30 03:42:04.885,40001,UTC+0100,AdY5LvqzUA,com.sec.android.app.shealth,2023-11-29 22:25:00.000,52eb6950-afde-433f-b1d2-fef59903400b,',
];

void main() {
  group('parseSleepCsv', () {
    test('parses real export rows with UTC timestamps', () {
      final sessions = SamsungHealthImportService.parseSleepCsv(_sleepCsv);

      expect(sessions, hasLength(3));
      expect(sessions.first.id, '057e4799-0515-4c36-9ffa-777fffe78bf9');
      // CSV times are UTC without 'Z'; the parser converts to local time.
      // Compare against UTC-anchored expectations so the test does not
      // depend on the runner's timezone.
      expect(
        sessions.first.start,
        DateTime.utc(2023, 11, 29, 21, 19).toLocal(),
      );
      expect(sessions.first.end, DateTime.utc(2023, 11, 30, 3, 41).toLocal());
      expect(
        sessions.first.end.difference(sessions.first.start),
        const Duration(hours: 6, minutes: 22),
      );
    });

    test('drops sessions shorter than 15 minutes', () {
      final lines = List<String>.from(_sleepCsv);
      lines[2] = lines[2].replaceAll(
        '2023-11-30 03:41:00.000',
        '2023-11-29 21:25:00.000',
      );
      final sessions = SamsungHealthImportService.parseSleepCsv(lines);
      expect(sessions, hasLength(2));
    });

    test('returns empty for missing columns', () {
      expect(SamsungHealthImportService.parseSleepCsv(['x', 'a,b']), isEmpty);
    });
  });

  group('parseSleepStageCsv', () {
    test('maps Samsung stage codes and groups by sleep_id', () {
      final byId = SamsungHealthImportService.parseSleepStageCsv(_stageCsv);

      final stages = byId['057e4799-0515-4c36-9ffa-777fffe78bf9']!;
      expect(stages.map((s) => s.type), [
        HealthDataType.SLEEP_LIGHT,
        HealthDataType.SLEEP_DEEP,
        HealthDataType.SLEEP_LIGHT,
        HealthDataType.SLEEP_AWAKE,
      ]);
      expect(
        stages.first.startTime,
        DateTime.utc(2023, 11, 29, 21, 19).toLocal(),
      ); // 21:19 UTC -> local, timezone-independent
    });

    test('stagesForSession clips stages outside the session', () {
      final sessions = SamsungHealthImportService.parseSleepCsv(_sleepCsv);
      final byId = SamsungHealthImportService.parseSleepStageCsv(_stageCsv);
      final stages = SamsungHealthImportService.stagesForSession(
        sessions.first,
        byId,
      );
      expect(stages, hasLength(4));
    });
  });
}
