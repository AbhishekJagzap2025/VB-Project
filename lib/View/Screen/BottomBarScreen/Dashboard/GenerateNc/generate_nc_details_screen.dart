// //Working 24/11
// import 'dart:convert';
// import 'dart:typed_data';
// import 'package:flutter/material.dart';
// import 'package:venkatesh_buildcon_app/Api/Apis/api_response.dart';
// import 'package:venkatesh_buildcon_app/Api/ResponseModel/GenerateNcResponseModel/fetch_allnc_data_model.dart';
// import 'package:venkatesh_buildcon_app/View/Constant/app_color.dart';
// import 'package:venkatesh_buildcon_app/View/Constant/app_string.dart';
// import 'package:venkatesh_buildcon_app/View/Screen/BottomBarScreen/Dashboard/GenerateNc/generate_nc_controller.dart';
// import 'package:venkatesh_buildcon_app/View/Screen/BottomBarScreen/Dashboard/GenerateNc/generated_nc_complete_details_screen.dart';
// import 'package:venkatesh_buildcon_app/View/Utils/extension.dart';
// import 'package:venkatesh_buildcon_app/View/Widgets/app_bar.dart';
// import 'package:venkatesh_buildcon_app/View/Widgets/back_to_home_button.dart';

// class GenerateNcDetailsScreen extends StatefulWidget {
//   final String? projectId;
//   final String? towerId;
//   final String? floorId;
//   final String? flatId;
//   final String? projectResponsible;
//   final String? activityTypeId;
//   final String? activityId;
//   final String? description;
//   final Uint8List? rectifiedImage;
//   final String? projectCreateDate;
//   final String ? customChecklistItem;
//   final bool fromMaker;

//   const GenerateNcDetailsScreen({
//     Key? key,
//     this.projectId,
//     this.towerId,
//     this.floorId,
//     this.flatId,
//     this.projectResponsible,
//     this.activityTypeId,
//     this.activityId,
//     this.description,
//     this.rectifiedImage,
//     this.projectCreateDate,
//     this.customChecklistItem,
//     this.fromMaker = false,

//   }) : super(key: key);

//   @override
//   State<GenerateNcDetailsScreen> createState() =>
//       _GenerateNcDetailsScreenState();
// }

// class _GenerateNcDetailsScreenState extends State<GenerateNcDetailsScreen> {
//   final GenerateNcController _controller = GenerateNcController();
//     final TextEditingController _customChecklistController = TextEditingController();

//   @override
//   void initState() {
//     super.initState();
//     _fetchData();
//   }

//   Future<void> _fetchData() async {
//     await _controller.fetchAllNcData();
//     setState(() {});
//   }

//   @override
//   Widget build(BuildContext context) {
//     final w = MediaQuery.of(context).size.width;
//     final h = MediaQuery.of(context).size.height;

//     return Scaffold(
//       appBar: AppBarWidget(
//         title: AppString.generatencDetails.boldRobotoTextStyle(fontSize: 20),
//       ),
//       floatingActionButton: const CommonBackToHomeButton(),
//       body: SafeArea(
//         child: _buildBody(context, w, h),
//       ),
//     );
//   }

//   Widget _buildImageCard(String? base64Image) {
//     Uint8List? imageBytes;
//     if (base64Image != null && base64Image.isNotEmpty) {
//       try {
//         imageBytes = base64Decode(base64Image);
//       } catch (e) {
//         debugPrint("Error decoding image: $e");
//       }
//     }

//     return Card(
//       margin: const EdgeInsets.symmetric(vertical: 8.0),
//       elevation: 5,
//       color: containerColor,
//       shape: RoundedRectangleBorder(
//         borderRadius: BorderRadius.circular(10),
//       ),
//       child: Padding(
//         padding: const EdgeInsets.all(16.0),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             const Text(
//               "Image:",
//               style: TextStyle(fontWeight: FontWeight.bold),
//             ),
//             const SizedBox(height: 8.0),
//             imageBytes != null
//                 ? ClipRRect(
//                     borderRadius: BorderRadius.circular(10),
//                     child: Image.memory(
//                       imageBytes,
//                       fit: BoxFit.cover,
//                       height: 150,
//                       width: double.infinity,
//                       errorBuilder: (context, error, stackTrace) {
//                         debugPrint("Error displaying image: $error");
//                         return const Text(
//                           "Error loading image",
//                           style: TextStyle(color: Colors.grey),
//                         );
//                       },
//                     ),
//                   )
//                 : const Text(
//                     "No image data available",
//                     style: TextStyle(color: Colors.red),
//                   ),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _buildBody(BuildContext context, double w, double h) {
//     final response = _controller.generateNcFetchResponse;

//     if (response.status == Status.LOADING) {
//       return const Center(child: CircularProgressIndicator());
//     } else if (response.status == Status.COMPLETE) {
//       final data = response.data;

//       if (data == null || data.isEmpty) {
//         return const Center(child: Text('No NC data available!'));
//       }

//       data.sort((FetchNcData a, FetchNcData b) {
//         return (b.ncId ?? 0).compareTo(a.ncId ?? 0);
//       });

//       return ListView.builder(
//         padding: EdgeInsets.symmetric(horizontal: w * 0.06, vertical: h * 0.02),
//         itemCount: data.length,
//         itemBuilder: (context, index) {
//           final nc = data[index];
//           return GestureDetector(
//             onTap: () {
//               Navigator.push(
//                 context,
//                 MaterialPageRoute(
//                   builder: (context) => GenerateNcCompleteDetailsScreen(
//                     ncId: nc?.ncId,
//                     projectId: nc?.projectInfoName,
//                     towerId: nc?.projectTowerName,
//                     floorId: nc?.projectFloorName,
//                     flatId: nc?.projectFlatsName,
//                     activityId: nc?.projectActivityName,
//                     activityTypeId: nc?.projectActTypeName,
//                     projectCreateDate: nc?.projectCreateDate,
//                     checklistLineId: nc?.projectCheckLineName,
//                     flagCategory: nc?.flagCategory,
//                     initialDescription: nc?.description,
//                     rectifiedImage: nc?.rectifiedImages,
//                     projectResponsible: nc?.projectResponsible,
//                     customChecklistItem: nc?.customChecklistItem,

//                   ),
//                 ),
//               );
//             },
//             child: Card(
//               margin: const EdgeInsets.symmetric(vertical: 8.0),
//               elevation: 5,
//               color: containerColor,
//               shape: RoundedRectangleBorder(
//                 borderRadius: BorderRadius.circular(10),
//               ),
//               child: Padding(
//                 padding: const EdgeInsets.all(16.0),
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     //  _buildDetailRow("ID", nc?.ncId),
//                     _buildDetailRow(
//                         "Date",
//                         nc.projectCreateDate != null
//                             ? _formatDate(nc?.projectCreateDate)
//                             : "Not Provided"),
//                     _buildDetailRow("Flag Category", nc?.flagCategory),
//                     _buildDetailRow("Project Name", nc?.projectInfoName),
//                     _buildDetailRow("Tower Name", nc?.projectTowerName),
//                     _buildDetailRow("Floor Name", nc?.projectFloorName ?? "No Floor Data"),
//                     _buildDetailRow("Flat Name", nc?.projectFlatsName ?? "No Flat Data"),
//                 //    _buildDetailRow("chechklist", nc?.projectCheckLineName ),

//                     //    _buildDetailRow("Activity Name", nc?.projectActivityName),

//                     // _buildImageCard(nc?.rectifiedImage), // Pass the image bytes directly
//                   ],
//                 ),
//               ),
//             ),
//           );
//         },
//       );
//     } else {
//       return Center(
//         child: Text(
//           response.message ?? 'Something went wrong.',
//           style: const TextStyle(color: Colors.red),
//         ),
//       );
//     }
//   }

//   String encodeImageToBase64(Uint8List imageBytes) {
//     return base64Encode(imageBytes);
//   }

//   Widget _buildDetailRow(String label, dynamic value) {
//     return Padding(
//       padding: const EdgeInsets.symmetric(vertical: 4.0),
//       child: Row(
//         children: [
//           Text(
//             "$label: ",
//             style: const TextStyle(fontWeight: FontWeight.bold),
//           ),
//           Expanded(
//             child: Text(
//               value?.toString() ?? 'Not Available',
//               textAlign: TextAlign.right,
//               style: TextStyle(color: Colors.grey[800]),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }

// String _formatDate(DateTime date) {
//   return '${date.day}-${date.month}-${date.year}';
// }

//working for maker applied filter 24/11
// import 'dart:convert';
// import 'dart:typed_data';
// import 'package:flutter/material.dart';
// import 'package:venkatesh_buildcon_app/Api/Apis/api_response.dart';
// import 'package:venkatesh_buildcon_app/Api/ResponseModel/GenerateNcResponseModel/fetch_allnc_data_model.dart';
// import 'package:venkatesh_buildcon_app/View/Constant/app_color.dart';
// import 'package:venkatesh_buildcon_app/View/Constant/app_string.dart';
// import 'package:venkatesh_buildcon_app/View/Screen/BottomBarScreen/Dashboard/GenerateNc/generate_nc_controller.dart';
// import 'package:venkatesh_buildcon_app/View/Screen/BottomBarScreen/Dashboard/GenerateNc/generated_nc_complete_details_screen.dart';
// import 'package:venkatesh_buildcon_app/View/Utils/extension.dart';
// import 'package:venkatesh_buildcon_app/View/Widgets/app_bar.dart';
// import 'package:venkatesh_buildcon_app/View/Widgets/back_to_home_button.dart';

// class GenerateNcDetailsScreen extends StatefulWidget {
//   final String? projectId;
//   final String? towerId;
//   final String? floorId;
//   final String? flatId;
//   final String? projectResponsible;
//   final String? activityTypeId;
//   final String? activityId;
//   final String? description;
//   final Uint8List? rectifiedImage;
//   final String? projectCreateDate;
//   final String? customChecklistItem;

//   final bool fromMaker; // 👈 Added flag for Maker

//   const GenerateNcDetailsScreen({
//     Key? key,
//     this.projectId,
//     this.towerId,
//     this.floorId,
//     this.flatId,
//     this.projectResponsible,
//     this.activityTypeId,
//     this.activityId,
//     this.description,
//     this.rectifiedImage,
//     this.projectCreateDate,
//     this.customChecklistItem,
//     this.fromMaker = false,
//   }) : super(key: key);

//   @override
//   State<GenerateNcDetailsScreen> createState() =>
//       _GenerateNcDetailsScreenState();
// }

// class _GenerateNcDetailsScreenState extends State<GenerateNcDetailsScreen> {
//   final GenerateNcController _controller = GenerateNcController();

//   // 👇 Local Search Controller (fix for error)
//   final TextEditingController searchController = TextEditingController();

//   final TextEditingController _customChecklistController =
//       TextEditingController();

//   @override
//   void initState() {
//     super.initState();
//     _fetchData();
//   }

//   Future<void> _fetchData() async {
//     await _controller.fetchAllNcData();
//     setState(() {});
//   }

//   @override
//   void dispose() {
//     searchController.dispose(); // 👈 REQUIRED
//     super.dispose();
//   }

//   @override
//   Widget build(BuildContext context) {
//     final w = MediaQuery.of(context).size.width;
//     final h = MediaQuery.of(context).size.height;

//     return Scaffold(
//       appBar: AppBarWidget(
//         title: AppString.generatencDetails.boldRobotoTextStyle(fontSize: 20),
//       ),
//       floatingActionButton: const CommonBackToHomeButton(),
//       body: SafeArea(
//         child: _buildBody(context, w, h),
//       ),
//     );
//   }

//   Widget _buildBody(BuildContext context, double w, double h) {
//     final response = _controller.generateNcFetchResponse;

//     if (response.status == Status.LOADING) {
//       return const Center(child: CircularProgressIndicator());
//     }

//     if (response.status == Status.COMPLETE) {
//       // final data = response.data;
//       final List<FetchNcData> data = response.data ?? [];

//       if (data == null || data.isEmpty) {
//         return const Center(child: Text('No NC data available!'));
//       }

//       // Sort recent first
//       //data.sort((a, b) => (b.ncId ?? 0).compareTo(a.ncId ?? 0));

//       data.sort((FetchNcData a, FetchNcData b) {
//         final idA = a.ncId ?? 0;
//         final idB = b.ncId ?? 0;
//         return idB.compareTo(idA);
//       });

//       // SEARCH FILTER (Maker Only)

//       List<FetchNcData> filteredList = data;

//       if (widget.fromMaker == true && searchController.text.trim().isNotEmpty) {
//         String query = searchController.text.toLowerCase();

//         filteredList = data.where((nc) {
//           return (nc.projectInfoName?.toLowerCase().contains(query) ?? false) ||
//               (nc.projectTowerName?.toLowerCase().contains(query) ?? false) ||
//               (nc.projectFloorName?.toLowerCase().contains(query) ?? false) ||
//               (nc.projectFlatsName?.toLowerCase().contains(query) ?? false) ||
//               (nc.flagCategory?.toLowerCase().contains(query) ?? false);
//         }).toList();
//       }

//       return Column(
//         children: [
//           // ------------------------------------
//           // SEARCH BAR — ONLY FOR MAKER
//           // ------------------------------------
//           if (widget.fromMaker == true)
//             Padding(
//               padding: EdgeInsets.symmetric(
//                 horizontal: w * 0.06,
//                 vertical: h * 0.015,
//               ),
//               child: TextField(
//                 controller: searchController,
//                 decoration: InputDecoration(
//                   hintText: "Search Parameter",
//                   prefixIcon: const Icon(Icons.search),
//                   suffixIcon: const Icon(Icons.filter_alt_outlined),
//                   filled: true,
//                   fillColor: Colors.white,
//                   border: OutlineInputBorder(
//                     borderRadius: BorderRadius.circular(10),
//                   ),
//                 ),
//                 onChanged: (value) => setState(() {}),
//               ),
//             ),

//           // ------------------------------------
//           // NC LIST
//           // ------------------------------------
//           Expanded(
//             child: ListView.builder(
//               padding: EdgeInsets.symmetric(
//                 horizontal: w * 0.06,
//                 vertical: h * 0.02,
//               ),
//               itemCount: filteredList.length,
//               itemBuilder: (context, index) {
//                 final nc = filteredList[index];

//                 return GestureDetector(
//                   onTap: () {
//                     Navigator.push(
//                       context,
//                       MaterialPageRoute(
//                         builder: (context) => GenerateNcCompleteDetailsScreen(
//                           ncId: nc.ncId,
//                           projectId: nc.projectInfoName,
//                           towerId: nc.projectTowerName,
//                           floorId: nc.projectFloorName,
//                           flatId: nc.projectFlatsName,
//                           activityId: nc.projectActivityName,
//                           activityTypeId: nc.projectActTypeName,
//                           projectCreateDate: nc.projectCreateDate,
//                           checklistLineId: nc.projectCheckLineName,
//                           flagCategory: nc.flagCategory,
//                           initialDescription: nc.description,
//                           rectifiedImage: nc.rectifiedImages,
//                           projectResponsible: nc.projectResponsible,
//                           customChecklistItem: nc.customChecklistItem,
//                         ),
//                       ),
//                     );
//                   },
//                   child: Card(
//                     margin: const EdgeInsets.symmetric(vertical: 8.0),
//                     elevation: 5,
//                     color: containerColor,
//                     shape: RoundedRectangleBorder(
//                       borderRadius: BorderRadius.circular(10),
//                     ),
//                     child: Padding(
//                       padding: const EdgeInsets.all(16.0),
//                       child: Column(
//                         crossAxisAlignment: CrossAxisAlignment.start,
//                         children: [
//                           _buildDetailRow(
//                             "Date",
//                             formatDateSafe(nc.projectCreateDate),
//                           ),
//                           _buildDetailRow(
//                               "Flag Category", nc.flagCategory ?? "NA"),
//                           _buildDetailRow(
//                               "Project Name", nc.projectInfoName ?? "NA"),
//                           _buildDetailRow(
//                               "Tower Name", nc.projectTowerName ?? "NA"),
//                           _buildDetailRow(
//                               "Floor Name", nc.projectFloorName ?? "No Floor"),
//                           _buildDetailRow(
//                               "Flat Name", nc.projectFlatsName ?? "No Flat"),
//                         ],
//                       ),
//                     ),
//                   ),
//                 );
//               },
//             ),
//           ),
//         ],
//       );
//     }

//     return Center(
//       child: Text(
//         response.message ?? 'Something went wrong.',
//         style: const TextStyle(color: Colors.red),
//       ),
//     );
//   }

//   Widget _buildDetailRow(String label, dynamic value) {
//     return Padding(
//       padding: const EdgeInsets.symmetric(vertical: 4.0),
//       child: Row(
//         children: [
//           Text(
//             "$label: ",
//             style: const TextStyle(fontWeight: FontWeight.bold),
//           ),
//           Expanded(
//             child: Text(
//               value?.toString() ?? 'Not Available',
//               textAlign: TextAlign.right,
//               style: TextStyle(color: Colors.grey[800]),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }

// // SAFE DATE PARSING FIX

// String formatDateSafe(dynamic date) {
//   if (date == null) return "Not Provided";

//   try {
//     DateTime parsed;

//     // If already DateTime → use it directly
//     if (date is DateTime) {
//       parsed = date;
//     }
//     // If String → parse it
//     else if (date is String) {
//       parsed = DateTime.parse(date);
//     }
//     // Unknown type
//     else {
//       return "Invalid Date";
//     }

//     return "${parsed.day}-${parsed.month}-${parsed.year}";
//   } catch (e) {
//     return "Invalid Date";
//   }
// }

// generate_nc_details_screen.dart
import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:venkatesh_buildcon_app/Api/Apis/api_response.dart';
import 'package:venkatesh_buildcon_app/Api/ResponseModel/GenerateNcResponseModel/fetch_allnc_data_model.dart';
import 'package:venkatesh_buildcon_app/View/Constant/app_color.dart';
import 'package:venkatesh_buildcon_app/View/Constant/app_string.dart';
import 'package:venkatesh_buildcon_app/View/Screen/BottomBarScreen/Dashboard/GenerateNc/generate_nc_controller.dart';
import 'package:venkatesh_buildcon_app/View/Screen/BottomBarScreen/Dashboard/GenerateNc/generated_nc_complete_details_screen.dart';
import 'package:venkatesh_buildcon_app/View/Screen/BottomBarScreen/Dashboard/nc_controller.dart';
import 'package:venkatesh_buildcon_app/View/Utils/extension.dart';
import 'package:venkatesh_buildcon_app/View/Widgets/app_bar.dart';
import 'package:venkatesh_buildcon_app/View/Widgets/back_to_home_button.dart';
import 'package:venkatesh_buildcon_app/View/Widgets/search_filter_row.dart';
import 'package:venkatesh_buildcon_app/View/Utils/app_routes.dart';

class GenerateNcDetailsScreen extends StatefulWidget {
  final String? projectId;
  final String? towerId;
  final String? floorId;
  final String? flatId;
  final String? projectResponsible;
  final String? activityTypeId;
  final String? activityId;
  final String? description;
  final Uint8List? rectifiedImage;
  final String? projectCreateDate;
  final String? customChecklistItem;

  final bool fromMaker; // show search & filter only when true

  const GenerateNcDetailsScreen({
    Key? key,
    this.projectId,
    this.towerId,
    this.floorId,
    this.flatId,
    this.projectResponsible,
    this.activityTypeId,
    this.activityId,
    this.description,
    this.rectifiedImage,
    this.projectCreateDate,
    this.customChecklistItem,
    this.fromMaker = false,
  }) : super(key: key);

  @override
  State<GenerateNcDetailsScreen> createState() =>
      _GenerateNcDetailsScreenState();
}

class _GenerateNcDetailsScreenState extends State<GenerateNcDetailsScreen> {
  final GenerateNcController _controller = GenerateNcController();

  // Reuse NcController to get searchController, filterIndex, selected values, applyFilter/clearFilter
  final NcController ncController = Get.find<NcController>();

  // local custom checklist controller (if used)
  final TextEditingController _customChecklistController =
      TextEditingController();

  @override
  void initState() {
    super.initState();
    _fetchData();
    // Make sure NcController has fetched filter lists (project/tower/etc).
    // If you fetch filters elsewhere that's fine. Here we're only reading controller state.
  }

  Future<void> _fetchData() async {
    await _controller.fetchAllNcData();
    setState(() {});
  }

  @override
  void dispose() {
    _customChecklistController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.of(context).size.width;
    final h = MediaQuery.of(context).size.height;

    return Scaffold(
      appBar: AppBarWidget(
        title: AppString.generatencDetails.boldRobotoTextStyle(fontSize: 20),
      ),
      floatingActionButton: const CommonBackToHomeButton(),
      body: SafeArea(
        child: _buildBody(context, w, h),
      ),
    );
  }

  Widget _buildImageCard(String? base64Image) {
    Uint8List? imageBytes;
    if (base64Image != null && base64Image.isNotEmpty) {
      try {
        imageBytes = base64Decode(base64Image);
      } catch (e) {
        debugPrint("Error decoding image: $e");
      }
    }

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8.0),
      elevation: 5,
      color: containerColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "Image:",
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8.0),
            imageBytes != null
                ? ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: Image.memory(
                      imageBytes,
                      fit: BoxFit.cover,
                      height: 150,
                      width: double.infinity,
                      errorBuilder: (context, error, stackTrace) {
                        debugPrint("Error displaying image: $error");
                        return const Text(
                          "Error loading image",
                          style: TextStyle(color: Colors.grey),
                        );
                      },
                    ),
                  )
                : const Text(
                    "No image data available",
                    style: TextStyle(color: Colors.red),
                  ),
          ],
        ),
      ),
    );
  }

  Widget _buildBody(BuildContext context, double w, double h) {
    final response = _controller.generateNcFetchResponse;

    if (response.status == Status.LOADING) {
      return const Center(child: CircularProgressIndicator());
    } else if (response.status == Status.COMPLETE) {
      // response.data is expected to be List<FetchNcData>
      final List<FetchNcData> data = (response.data is List<FetchNcData>)
          ? (response.data as List<FetchNcData>)
          : (response.data ?? []).cast<FetchNcData>();

      if (data.isEmpty) {
        return const Center(child: Text('No NC data available!'));
      }

      // sort latest first (safe comparator)
      data.sort((FetchNcData a, FetchNcData b) {
        final int idA = a.ncId ?? 0;
        final int idB = b.ncId ?? 0;
        return idB.compareTo(idA);
      });

      // Build filteredList from data applying maker search & filter (if enabled)
      List<FetchNcData> filteredList = List<FetchNcData>.from(data);

      // Apply NcController filter (if any) — only when maker opened with fromMaker true
      if (widget.fromMaker == true) {
        // Apply filterIndex from ncController if set
        if (ncController.filterIndex != 0) {
          String? filterValue;
          switch (ncController.filterIndex) {
            case 1:
              filterValue = ncController.selectedTower?.towerName;
              break;
            case 2:
              filterValue = ncController.selectedFlatData?.flatName;
              break;
            case 3:
              filterValue = ncController.selectedFlatActivity?.activityName;
              break;
            case 4:
              filterValue =
                  ncController.selectedFlatActivityType?.activityTypeName;
              break;
            case 5:
              filterValue = ncController.selectedFlatChecklist?.checklistName;
              break;
            case 6:
              filterValue = ncController.selectedFloorData?.floorName;
              break;
            case 7:
              filterValue = ncController.selectedFloorActivity?.activityName;
              break;
            case 8:
              filterValue = ncController.selectedFloorChecklist?.checklistName;
              break;
            default:
              filterValue = null;
          }

          if (filterValue != null && filterValue.trim().isNotEmpty) {
            final String fLower = filterValue.toLowerCase();
            filteredList = filteredList.where((nc) {
              // compare relevant field based on filterIndex
              switch (ncController.filterIndex) {
                case 1:
                  return (nc.projectTowerName ?? "").toLowerCase() == fLower;
                case 2:
                  return (nc.projectFlatsName ?? "").toLowerCase() == fLower;
                case 3:
                  return (nc.projectActivityName ?? "").toLowerCase() == fLower;
                case 4:
                  return (nc.projectActTypeName ?? "").toLowerCase() == fLower;
                case 5:
                  return (nc.projectCheckLineName ?? "").toLowerCase() ==
                      fLower;
                case 6:
                  return (nc.projectFloorName ?? "").toLowerCase() == fLower;
                case 7:
                  return (nc.projectActivityName ?? "").toLowerCase() == fLower;
                case 8:
                  return (nc.projectCheckLineName ?? "").toLowerCase() ==
                      fLower;
                default:
                  return true;
              }
            }).toList();
          }
        }

        // Apply search text (searchController is in ncController)
        final String query = (ncController.searchController.text ?? "").trim();
        if (query.isNotEmpty) {
          final String qlower = query.toLowerCase();
          filteredList = filteredList.where((nc) {
            return (nc.projectInfoName ?? "").toLowerCase().contains(qlower) ||
                (nc.projectTowerName ?? "").toLowerCase().contains(qlower) ||
                (nc.projectFloorName ?? "").toLowerCase().contains(qlower) ||
                (nc.projectFlatsName ?? "").toLowerCase().contains(qlower) ||
                (nc.flagCategory ?? "").toLowerCase().contains(qlower) ||
                (nc.projectActivityName ?? "").toLowerCase().contains(qlower);
          }).toList();
        }
      }

      return Column(
        children: [
          // SEARCH + FILTER ROW (reuse same UI as NcDetailsScreen)
          if (widget.fromMaker == true)
            Padding(
              padding: EdgeInsets.symmetric(
                  horizontal: w * 0.06, vertical: h * 0.015),
              child: SearchAndFilterRow(
                controller: ncController.searchController,
                hintText: "Search Parameter",
                onChanged: (v) {
                  setState(() {});
                },
                onTap: () {
                  // Open same FilterScreen as main screen
                  Get.toNamed(Routes.filterScreen);
                },
              ),
            ),

          // show applied filter label only if not null (reuse same logic)
          if (widget.fromMaker == true &&
              ncController.filterIndex != 0 &&
              _filterAppliedValue(ncController) != null)
            Padding(
              padding: EdgeInsets.symmetric(horizontal: w * 0.06),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  "Filter applied for :  "
                      .boldRobotoTextStyle(fontSize: 15, fontColor: appColor),
                  Flexible(
                    child: _filterAppliedValue(ncController)!
                        .regularRobotoTextStyle(
                            maxLine: 10,
                            fontSize: 14,
                            textAlign: TextAlign.start,
                            textOverflow: TextOverflow.ellipsis),
                  ),
                ],
              ).paddingSymmetric(vertical: h * 0.017),
            ),

          // NC list
          Expanded(
            child: ListView.builder(
              padding: EdgeInsets.symmetric(
                  horizontal: w * 0.06, vertical: h * 0.02),
              itemCount: filteredList.length,
              itemBuilder: (context, index) {
                final nc = filteredList[index];
                return GestureDetector(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => GenerateNcCompleteDetailsScreen(
                          ncId: nc.ncId,
                          projectId: nc.projectInfoName,
                          towerId: nc.projectTowerName,
                          floorId: nc.projectFloorName,
                          flatId: nc.projectFlatsName,
                          activityId: nc.projectActivityName,
                          activityTypeId: nc.projectActTypeName,
                          projectCreateDate: nc.projectCreateDate,
                          checklistLineId: nc.projectCheckLineName,
                          flagCategory: nc.flagCategory,
                          initialDescription: nc.description,
                          rectifiedImage: nc.rectifiedImages,
                          projectResponsible: nc.projectResponsible,
                          customChecklistItem: nc.customChecklistItem,
                          overallRemarks: nc.overallRemarks,
                          closeImage: nc.closeImage,
                        ),
                      ),
                    );
                  },
                  child: Card(
                    margin: const EdgeInsets.symmetric(vertical: 8.0),
                    elevation: 5,
                    color: containerColor,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildDetailRow(
                            "Date",
                            _formatDynamicDate(nc.projectCreateDate),
                          ),
                          _buildDetailRow(
                              "Flag Category", nc.flagCategory ?? "NA"),
                          _buildDetailRow(
                              "Project Name", nc.projectInfoName ?? "NA"),
                          _buildDetailRow(
                              "Tower Name", nc.projectTowerName ?? "NA"),
                          _buildDetailRow(
                              "Floor Name", nc.projectFloorName ?? "No Floor"),
                          _buildDetailRow(
                              "Flat Name", nc.projectFlatsName ?? "No Flat"),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      );
    } else {
      return Center(
        child: Text(
          response.message ?? 'Something went wrong.',
          style: const TextStyle(color: Colors.red),
        ),
      );
    }
  }

  String? _filterAppliedValue(NcController controller) {
    switch (controller.filterIndex) {
      case 1:
        return controller.selectedTower?.towerName;
      case 2:
        return controller.selectedFlatData?.flatName;
      case 3:
        return controller.selectedFlatActivity?.activityName;
      case 4:
        return controller.selectedFlatActivityType?.activityTypeName;
      case 5:
        return controller.selectedFlatChecklist?.checklistName;
      case 6:
        return controller.selectedFloorData?.floorName;
      case 7:
        return controller.selectedFloorActivity?.activityName;
      case 8:
        return controller.selectedFloorChecklist?.checklistName;
      default:
        return null;
    }
  }

  Widget _buildDetailRow(String label, dynamic value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        children: [
          Text(
            "$label: ",
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          Expanded(
            child: Text(
              value?.toString() ?? 'Not Available',
              textAlign: TextAlign.right,
              style: TextStyle(color: Colors.grey[800]),
            ),
          ),
        ],
      ),
    );
  }

  String _formatDynamicDate(dynamic date) {
    if (date == null) return "Not Provided";
    try {
      DateTime parsed;
      if (date is DateTime)
        parsed = date;
      else if (date is String)
        parsed = DateTime.parse(date);
      else
        return "Invalid Date";
      return "${parsed.day}-${parsed.month}-${parsed.year}";
    } catch (e) {
      return "Invalid Date";
    }
  }
}
