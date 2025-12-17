import 'dart:io';
//import 'dart:nativewrappers/_internal/vm/lib/core_patch.dart';

import 'package:flutter/material.dart';

class FetchAllNcDataResponseModel {
  final String status;
  final List<FetchNcData> fetchNcData;

  FetchAllNcDataResponseModel(
      {required this.status, required this.fetchNcData});
//25/11
  factory FetchAllNcDataResponseModel.fromJson(Map<String, dynamic> json) {
    return FetchAllNcDataResponseModel(
      status: json['status'],
      fetchNcData:
          (json['ncs'] as List).map((e) => FetchNcData.fromJson(e)).toList(),
    );
  }
  //4.5
//   factory FetchAllNcDataResponseModel.fromList(List<dynamic> jsonList) {
//   final json = jsonList[0];
//   return FetchAllNcDataResponseModel(
//     status: json['status'],
//     fetchNcData: (json['ncs'] as List)
//         .map((e) => FetchNcData.fromJson(e))
//         .toList(),
//   );
// }
//4.10
// factory FetchAllNcDataResponseModel.fromJson(Map<String, dynamic> json) {
//   return FetchAllNcDataResponseModel(
//     status: json['status'] ?? "",
//     fetchNcData: (json['ncs'] as List)
//         .map((e) => FetchNcData.fromJson(e))
//         .toList(),
//   );
// }
}

class FetchNcData {
  int? ncId;
  int? projectInfoId;
  int? projectTowerId;
  int? projectFloorId;
  int? projectFlatsId;
  int? projectActivityId;
  int? projectActTypeId;
  int? projectCheckLineId;
  String? projectInfoName;
  String? projectTowerName;
  String? projectFloorName;
  String? projectFlatsName;
  String? projectActivityName;
  String? projectActTypeName;
  String? projectCheckLineName;
  String? projectResponsible;
  DateTime? projectCreateDate;
  List<dynamic>? rectifiedImages;
  String? customChecklistItem;
  String? description;
  String? flagCategory;
  String? overallRemarks;
  List<dynamic>? closeImage;
  //List<CloseImageModel> closeImage = [];
// List<dynamic>? images;  // main images

  FetchNcData({
    this.ncId,
    this.projectInfoId,
    this.projectTowerId,
    this.projectFloorId,
    this.projectFlatsId,
    this.projectActivityId,
    this.projectActTypeId,
    this.projectCheckLineId,
    this.projectInfoName,
    this.projectTowerName,
    this.projectFloorName,
    this.projectActTypeName,
    this.projectActivityName,
    this.projectCheckLineName,
    this.projectFlatsName,
    this.projectResponsible,
    this.projectCreateDate,
    this.description,
    this.flagCategory,
    this.rectifiedImages,
    this.customChecklistItem,
    this.overallRemarks,
    this.closeImage,
  });

  FetchNcData.fromJson(Map<String, dynamic> json) {
    // String? rectifiedImagePath = json['rectified_image']?.toString();
    // File? rectifiedImage = rectifiedImagePath != null ? File(rectifiedImagePath) : null;

    ncId = _parseInt(json['nc_id']);
    projectInfoId = _parseInt(json['project_info_id']);
    projectTowerId = _parseInt(json['project_tower_id']);
    projectFloorId = _parseInt(json['project_floor_id']);
    projectFlatsId = _parseInt(json['project_flats_id']);
    projectActivityId = _parseInt(json['project_activity_id']);
    projectActTypeId = _parseInt(json['project_act_type_id']);
    projectCheckLineId = _parseInt(json['project_check_line_id']);
    projectInfoName = _parseString(json['project_info_name']);
    projectTowerName = _parseString(json['project_tower_name']);
    projectFloorName = _parseString(json['project_floor_name']);
    projectActTypeName = _parseString(json['project_act_type_name']);
    projectFlatsName = _parseString(json['project_flats_name']);
    projectActivityName = _parseString(json['project_activity_name']);
    projectCheckLineName = _parseString(json['project_check_line_name']);
    projectResponsible = _parseString(json['project_responsible']);
    flagCategory = _parseString(json['flag_category']);
    customChecklistItem = _parseString(json['custom_checklist_item']);
    description = _parseString(json['description']);
    overallRemarks = _parseString(json['overall_remarks']);

    // Parse rectified images here
    if (json['rectified_images'] != null) {
      rectifiedImages = json['rectified_images'] as List<dynamic>;
    } else {
      rectifiedImages = [];
    }
    //close image
    closeImage = json['close_image'] ?? [];
    // closeImage = json['close_image'] != null
    // ? List<CloseImageModel>.from(
    //     json['close_image'].map((x) => CloseImageModel.fromJson(x)))
    // : [];
    //main images
//     images = json['images'] ?? [];
// rectifiedImages = json['rectified_images'] ?? [];
// closeImage = json['close_image'] ?? [];
//

    projectCreateDate =
        DateTime.tryParse(json['date']?.toString() ?? '') ?? DateTime.now();
  }

  int? _parseInt(dynamic value) {
    try {
      if (value is int) {
        return value;
      } else if (value is String) {
        return int.tryParse(value);
      } else if (value is bool) {
        return value ? 1 : 0;
      }
    } catch (e) {
      print('Error parsing int: $value');
    }
    return null;
  }

  String? _parseString(dynamic value) {
    if (value is String) {
      return value;
    } else if (value is bool) {
      return value ? 'true' : 'false';
    } else if (value != null) {
      return value.toString();
    }
    return null;
  }

  Map<String, dynamic> toJson() {
    return {
      'nc_id': ncId,
      'project_info_id': projectInfoId,
      'project_tower_id': projectTowerId,
      'project_floor_id': projectFloorId,
      'project_flats_id': projectFlatsId,
      'project_activity_id': projectActivityId,
      'project_act_type_id': projectActTypeId,
      'project_check_line_id': projectCheckLineId,
      'project_info_name': projectInfoName,
      'project_tower_name': projectTowerName,
      'project_floor_name': projectFloorName,
      'project_flats_name': projectFlatsName,
      'project_act_type_name': projectActTypeName,
      'project_activity_name': projectActivityName,
      'project_check_line_name': projectCheckLineName,
      'project_responsible': projectResponsible,
      'projectCreateDate': projectCreateDate,
      'description': description,
      'flag_category': flagCategory,
      'rectified_images': rectifiedImages,
      'custom_checklist_item': customChecklistItem,
      'overall_remarks': overallRemarks,
      'close_image': closeImage,
    };
  }
}
