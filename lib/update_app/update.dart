import 'dart:io';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:upgrader/upgrader.dart';
import 'package:url_launcher/url_launcher.dart';

class UpdateVersion {
  Future<void> checkVersion(BuildContext context) async {
    final PackageInfo packageInfo = await PackageInfo.fromPlatform();

    if (Platform.isAndroid) {
      final playStore = PlayStoreSearchAPI();
      // playStore.debugLogging = true;
      final results = await playStore.lookupById(packageInfo.packageName, language: 'th', country: 'th');
      print('results: $results');
      if (results == null) {
        return;
      }

      final description = playStore.description(results);
      final minAppVersion = playStore.minAppVersion(results);
      final releaseNotes = playStore.releaseNotes(results);

      final version = playStore.version(results).toString();
      final version_old = packageInfo.version;

      print('version: $version');
      print('version_old: $version_old');
      print('description: $description');
      print('releaseNotes: $releaseNotes');

      var array0_old = version_old.split(".")[0];
      var array0_new = version.split(".")[0];

      var array1_old = version_old.split(".")[1];
      var array1_new = version.split(".")[1];

      var array2_old = version_old.split(".")[2];
      var array2_new = version.split(".")[2];
      var update = false;
      if (int.parse(array0_new) > int.parse(array0_old)) {
        update = true;
      } else if (int.parse(array1_new) > int.parse(array1_old)) {
        update = true;
      } else {
        if (int.parse(array2_new) > int.parse(array2_old)) {
          update = true;
        }
      }
      if (update) {
        String txt = '';
        txt = 'เวอร์ชั่น ${version}\n${releaseNotes}';
        bool ok = await AlertDialogs().Alert(context, 'แจ้งเตือนอัพเดทเวอร์ชั่น', txt, okText: 'อัพเดทตอนนี้');
        if (ok) {
          // final url = playStore.lookupURLById(packageInfo.packageName, country: 'TH', language: 'th')!;
          final url = 'https://play.google.com/apps/internaltest/4700907609613555846';
          await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
          exit(0);
        }
      }
    } else if (Platform.isIOS) {
      final iTunes = ITunesSearchAPI();
      // iTunes.debugLogging = true;
      final resultsFuture = await iTunes.lookupByBundleId(packageInfo.packageName, language: 'th', country: 'th');
      if (resultsFuture == null) {
        return;
      }
      print('results: $resultsFuture');
      final version = iTunes.version(resultsFuture).toString();
      final version_old = packageInfo.version;
      final descriptioniTunes = iTunes.description(resultsFuture);
      final releaseNotesiTunes = iTunes.releaseNotes(resultsFuture);
      print('versioniTunes: $version');
      // print('descriptioniTunes: $descriptioniTunes');
      print('releaseNotesiTunes: $releaseNotesiTunes');

      var array0_old = version_old.split(".")[0];
      var array0_new = version.split(".")[0];

      var array1_old = version_old.split(".")[1];
      var array1_new = version.split(".")[1];

      var array2_old = version_old.split(".")[2];
      var array2_new = version.split(".")[2];
      var update = false;
      if (int.parse(array0_new) > int.parse(array0_old)) {
        update = true;
      } else if (int.parse(array1_new) > int.parse(array1_old)) {
        update = true;
      } else {
        if (int.parse(array2_new) > int.parse(array2_old)) {
          update = true;
        }
      }
      if (update) {
        String txt = '';
        txt = 'เวอร์ชั่น ${version}\n${releaseNotesiTunes}';
        bool ok = await AlertDialogs().Alert(context, 'แจ้งเตือนอัพเดทเวอร์ชั่น', txt, okText: 'อัพเดทตอนนี้');
        if (ok) {
          // final url = iTunes.lookupURLById(packageInfo.packageName, country: 'TH')!;
          final url = 'https://apps.apple.com/app/washlover-driver/id6755791098';
          await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
          exit(0);
        }
      }
    }
  }
}

class AlertDialogs {
  Future<bool> Alert(BuildContext context, String title, String content, {String okText = 'ตกลง'}) async {
    // todo : showDialog for ios
    bool ok = await showCupertinoDialog(
      context: context,
      builder: (context) => CupertinoAlertDialog(
        title: Text(title, style: Theme.of(context).textTheme.bodyLarge!.copyWith(fontWeight: FontWeight.bold)),
        content: Text(content, style: Theme.of(context).textTheme.bodyMedium!, textAlign: TextAlign.start),
        actions: <Widget>[
          CupertinoDialogAction(
            isDefaultAction: true,
            child: Text(okText, style: Theme.of(context).textTheme.bodyLarge!.copyWith(fontWeight: FontWeight.bold)),
            onPressed: () => Navigator.of(context).pop(true),
          ),
        ],
      ),
    );
    return ok;
  }
}
