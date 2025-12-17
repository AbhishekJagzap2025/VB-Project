import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_speed_dial/flutter_speed_dial.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'dart:io';
import 'package:venkatesh_buildcon_app/Api/Repo/project_repo.dart';
import 'package:venkatesh_buildcon_app/Api/ResponseModel/GenerateNcResponseModel/fetch_allnc_data_model.dart';
import 'package:venkatesh_buildcon_app/Api/ResponseModel/GenerateNcResponseModel/generate_nc_close_state_model.dart';
import 'package:venkatesh_buildcon_app/Api/ResponseModel/notification_res_model.dart';
import 'package:venkatesh_buildcon_app/Api/Services/base_service.dart';
import 'package:venkatesh_buildcon_app/View/Screen/BottomBarScreen/Dashboard/GenerateNc/generate_nc_details_screen.dart';
import 'package:venkatesh_buildcon_app/View/Utils/app_layout.dart';
import 'package:venkatesh_buildcon_app/View/Utils/extension.dart';
import 'package:venkatesh_buildcon_app/View/Widgets/app_bar.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:image_painter/image_painter.dart';
import 'package:venkatesh_buildcon_app/View/Screen/BottomBarScreen/Dashboard/GenerateNc/nc_image_capture_screen.dart';

class GenerateNcCompleteDetailsScreen extends StatefulWidget {
  final String? projectId;
  final String? towerId;
  final String? floorId;
  final String? flatId;
  final String? projectResponsible;
  final String? flagCategory;
  final String? activityId;
  final String? activityTypeId;
  final String? checklistLineId;
  final String? initialDescription;
  final List<dynamic>? rectifiedImage;
  final DateTime? projectCreateDate;
  int? ncId;
  final String? customChecklistItem;
  final String? overallRemarks;
  final List<dynamic>? closeImage;
  final List<dynamic>? images;

  GenerateNcCompleteDetailsScreen({
    super.key,
    this.projectId,
    this.towerId,
    this.floorId,
    this.flatId,
    this.flagCategory,
    this.activityId,
    this.activityTypeId,
    this.checklistLineId,
    this.initialDescription,
    this.rectifiedImage,
    this.projectCreateDate,
    this.ncId,
    this.projectResponsible,
    this.customChecklistItem,
    this.overallRemarks,
    this.closeImage,
    this.images,
  });

  @override
  State<GenerateNcCompleteDetailsScreen> createState() =>
      _GenerateNcCompleteDetailsScreenState();
}

class _GenerateNcCompleteDetailsScreenState
    extends State<GenerateNcCompleteDetailsScreen> {
  String state = "open";
  bool isFormSubmitted = false;
  bool isLoading = false;

  List<File> closeImages = [];

  //String? closeImageUrl;
  String? overallRemark;
  final TextEditingController _descriptionController = TextEditingController();

  final ImagePicker _picker = ImagePicker();
  int? ncId;

  @override
  void initState() {
    super.initState();
    _loadState();
    overallRemark = widget.overallRemarks;
    //_descriptionController.text = widget.initialDescription ?? '';
  }

  Future<void> _loadState() async {
    if (widget.ncId == null) return;

    SharedPreferences prefs = await SharedPreferences.getInstance();

    setState(() {
      state = prefs.getString('nc_state_${widget.ncId}') ?? "open";
      isFormSubmitted = state == "done";
    });

    final directory = await getApplicationDocumentsDirectory();
    final String path = '${directory.path}/close_image_${widget.ncId}.png';
    final File imageFile = File(path);
    if (await imageFile.exists()) {
      setState(() {
        closeImages = [imageFile];
      });
    }

    // final savedDescription =
    //     prefs.getString('overall_remarks_${widget.ncId}');
    // if (savedDescription != null && savedDescription.isNotEmpty) {
    //   setState(() {
    //     overallRemark = savedDescription;
    //     isFormSubmitted = true;
    //   });
    // }
    final savedRemark = prefs.getString('overall_remarks_${widget.ncId}');
    if (savedRemark != null && savedRemark.isNotEmpty) {
      setState(() {
        overallRemark = savedRemark;
      });
    }
  }

  Future<void> _saveState(String newState) async {
    if (widget.ncId == null) return;
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setString('nc_state_${widget.ncId}', newState);
  }

  void _showSnackbar(String message, {bool isSuccess = true}) {
    if (isSuccess) {
      successSnackBar("Success", message);
    } else {
      errorSnackBar("Error", message);
    }
  }

  Future<void> _submitForm() async {
    if (overallRemark == null || overallRemark!.isEmpty) {
      _showSnackbar("Description is required.", isSuccess: false);
      return;
    }
    // if (closeImages == null) {
    //   _showSnackbar("Close image is required.", isSuccess: false);
    //   return;
    // }
    if (closeImages.isEmpty) {
      _showSnackbar("Close image is required.", isSuccess: false);
      return;
    }

    setState(() {
      isLoading = true;
    });
//

    try {
      //String? base64Image = await _uploadImage();
      List<String> encodedImages = [];

      for (File img in closeImages) {
        Uint8List bytes = await img.readAsBytes();
        encodedImages.add("data:image/jpeg;base64,${base64Encode(bytes)}");
      }
// body['image'] = encodedImages;
      Map<String, dynamic> body = {
        'nc_id': widget.ncId,
        'status': state,
        'overall_remarks': overallRemark,
        //'image': base64Image ?? '',
        'image': encodedImages,
      };

      var response =
          await ProjectRepo().closencstateRepo(widget.ncId as int, map: body);

      if (response is GenerateNcCloseStateResponseModel) {
        if (response.status == 'success') {
          _showSnackbar("NC closed successfully!");
          setState(() {
            state = "done";
            isFormSubmitted = true;
            isLoading = false; // ✅ Hide loading 17/11
          });
          _saveState("done");
          // _saveImageLocally(closeImages!);

          SharedPreferences prefs = await SharedPreferences.getInstance();
          await prefs.setString(
              'overall_remarks_${widget.ncId}', overallRemark!);

          // FETCH UPDATED NC FROM BACKEND (VERY IMPORTANT)
          var updatedNcList = await ProjectRepo().ncfetchalldataRepo();

// Find the NC that was just updated
          var updatedNc = updatedNcList.fetchNcData
              .firstWhere((e) => e.ncId == widget.ncId);

// NOW NAVIGATE WITH UPDATED DATA
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (context) => GenerateNcCompleteDetailsScreen(
                ncId: updatedNc.ncId,
                projectId: updatedNc.projectInfoName,
                towerId: updatedNc.projectTowerName,
                floorId: updatedNc.projectFloorName,
                flatId: updatedNc.projectFlatsName,
                activityId: updatedNc.projectActivityName,
                activityTypeId: updatedNc.projectActTypeName,
                checklistLineId: updatedNc.projectCheckLineName,
                initialDescription: updatedNc.description,
                rectifiedImage: updatedNc.rectifiedImages,
                projectCreateDate: updatedNc.projectCreateDate,
                projectResponsible: updatedNc.projectResponsible,
                customChecklistItem: updatedNc.customChecklistItem,
                flagCategory: updatedNc.flagCategory,

                //
                overallRemarks: updatedNc.overallRemarks,
                closeImage: updatedNc.closeImage,
              ),
            ),
          );
        } else {
          setState(() {
            isLoading = false; // ✅ Hide loading
          });
          //
          _showSnackbar(response.message ?? "Failed to submit form.",
              isSuccess: false);
        }
      } else {
        debugPrint("Response type: ${response.runtimeType}");
        _showSnackbar("NC closed successfully!");
        setState(() {
          state = "done";
          isFormSubmitted = true;

          isLoading = false;
        });
        _saveState("done");
        //  _saveImageLocally(closeImages!);

        SharedPreferences prefs = await SharedPreferences.getInstance();
        await prefs.setString('overall_remarks_${widget.ncId}', overallRemark!);

        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => GenerateNcDetailsScreen(),
          ),
        );
      }
    } catch (e) {
      debugPrint("Error in _submitForm: $e");

      if (e.toString().contains('Connection closed while receiving data') ||
          e.toString().contains('ClientException')) {
        _showSnackbar("NC closed successfully!");
        setState(() {
          state = "done";
          isFormSubmitted = true;

          isLoading = false;
        });
        _saveState("done");
        // _saveImageLocally(closeImages!);

        SharedPreferences prefs = await SharedPreferences.getInstance();
        await prefs.setString('overall_remarks_${widget.ncId}', overallRemark!);

        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => GenerateNcDetailsScreen(),
          ),
        );
      } else {
        //17/11
        setState(() {
          isLoading = false; // ✅ Hide loading
        });
        //
        // Actual error occurred
        _showSnackbar("Failed to submit form: ${e.toString()}",
            isSuccess: false);
      }
    }
  }
//===========================>

  void _toggleState() {
    if (state == "done") {
      _showSnackbar("Cannot change state after submission.", isSuccess: false);
      return;
    }

    setState(() {
      if (state == "open") {
        state = "close";
      } else if (state == "close") {
        state = "open";
      }
    });
    _saveState(state);
  }

  @override
  Widget build(BuildContext context) {
    double h = MediaQuery.of(context).size.height;
    double w = MediaQuery.of(context).size.width;

    return Stack(
      children: [
        Scaffold(
          //
          appBar: AppBarWidget(
            title: widget.flagCategory?.boldRobotoTextStyle(fontSize: 20),
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildDetailRow(
                    "Date",
                    widget.projectCreateDate != null
                        ? _formatDate(widget.projectCreateDate!)
                        : "Not Provided"),
                _buildDetailRow("Flag Category", widget.flagCategory),
                _buildDetailRow(
                    "Project Responsible", widget.projectResponsible),
                _buildDetailRow("Project Name", widget.projectId),
                _buildDetailRow("Tower Name", widget.towerId),
                _buildDetailRow("Floor", widget.floorId ?? "No Floor Data"),
                _buildDetailRow("Flat", widget.flatId ?? "No Flat Data"),
                _buildDetailRow("Activity", widget.activityId),
                _buildDetailRow("Activity Type", widget.activityTypeId),
                _buildDetailRow("Checklist Line", widget.checklistLineId),
                _buildDetailRow("Custom Checklist",
                    widget.customChecklistItem ?? "Not Provided"),
                _buildDetailRow("Description", widget.initialDescription),
                (widget.rectifiedImage != null &&
                        widget.rectifiedImage!.isNotEmpty)
                    ? _buildRectifiedImages(widget.rectifiedImage!)
                    : _buildDetailRow("Image", null),
                if (isFormSubmitted) ...[
                  if (widget.closeImage != null &&
                      widget.closeImage!.isNotEmpty)
                    _buildBackendCloseImages(widget.closeImage!),
                  if (overallRemark != null && overallRemark!.isNotEmpty)
                    _buildDetailRow("Overall Remark", overallRemark),
                ] else ...[
                  TextField(
                    maxLines: 2,
                    decoration: InputDecoration(
                      labelText: "Overall Remark",
                      border: OutlineInputBorder(),
                    ),
                    onChanged: (value) => overallRemark = value,
                  ),
                  const SizedBox(height: 20),
                  NcImageCaptureWidget(
                    initialImages: closeImages,
                    onImagesUpdated: (updatedList) {
                      setState(() {
                        closeImages = updatedList;
                      });
                    },
                  ),
                ],
              ],
            ),
          ),
          floatingActionButton: isFormSubmitted
              ? null
              : SpeedDial(
                  icon: state == "open" ? Icons.open_in_new : Icons.close,
                  backgroundColor: Colors.green,
                  children: [
                    SpeedDialChild(
                      label: 'Open',
                      onTap: () {
                        _toggleState();
                        _showSnackbar("State changed to Open.");
                      },
                    ),
                    SpeedDialChild(
                      label: 'Close',
                      onTap: () {
                        if (state == "close") _submitForm();
                      },
                    ),
                  ],
                ),
          // ); Scaffold previous
        ),
        if (isLoading)
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Container(
              padding: const EdgeInsets.all(16.0),
              decoration: BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.2),
                    blurRadius: 8,
                    offset: const Offset(0, -2),
                  ),
                ],
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(
                    valueColor: AlwaysStoppedAnimation<Color>(Colors.black),
                    strokeWidth: 3,
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }

//Fetch close image from backend 25/11
  Widget _buildBackendCloseImages(List<dynamic> closeImages) {
    const String baseUrl = "http://157.245.102.113:8069";

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text("Close Images",
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        SizedBox(height: 10),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: closeImages.map((img) {
            final urlPath = img["url"] ?? "";
            final fullUrl =
                urlPath.startsWith("http") ? urlPath : "$baseUrl$urlPath";

            return GestureDetector(
              onTap: () => showDialog(
                context: context,
                builder: (_) => Dialog(
                  backgroundColor: Colors.black,
                  insetPadding: EdgeInsets.zero,
                  child: InteractiveViewer(
                    child: Image.network(
                      fullUrl,
                      fit: BoxFit.contain,
                    ),
                  ),
                ),
              ),
              child: Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(10),
                  image: DecorationImage(
                    image: NetworkImage(fullUrl),
                    fit: BoxFit.cover,
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildDetailRow(String label, String? value) {
    if (label == "Image" && value != null && value.isNotEmpty) {
      try {
        Uint8List decodedImage = base64Decode(value);
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 12.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 18.0,
                  color: Colors.black87,
                ),
              ),
              const SizedBox(height: 4.0),
              Container(
                height: 200,
                width: double.infinity,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8.0),
                  border: Border.all(color: Colors.grey[400]!),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8.0),
                  child: Image.memory(
                    decodedImage,
                    fit: BoxFit.cover,
                  ),
                ),
              ),
            ],
          ),
        );
      } catch (e) {
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 12.0),
          child: Text(
            "No image.",
            style: TextStyle(color: Colors.black, fontSize: 16.0),
          ),
        );
      }
    } else if (label == "Close Image" && value != null && value.isNotEmpty) {
      try {
        Uint8List decodedImage = base64Decode(value);
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 12.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 18.0,
                  color: Colors.black87,
                ),
              ),
              const SizedBox(height: 4.0),
              Container(
                height: 200,
                width: double.infinity,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8.0),
                  border: Border.all(color: Colors.grey[400]!),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8.0),
                  child: Image.memory(
                    decodedImage,
                    fit: BoxFit.cover,
                  ),
                ),
              ),
            ],
          ),
        );
      } catch (e) {
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 12.0),
          child: Text(
            "Failed to load close image.",
            style: TextStyle(color: Colors.red, fontSize: 16.0),
          ),
        );
      }
    }

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 18.0,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 4.0),
          Container(
            width: double.infinity,
            child: TextFormField(
              initialValue: value ?? "Not Provided",
              enabled: false,
              maxLines: null,
              style: const TextStyle(
                fontSize: 16.0,
                color: Colors.black54,
              ),
              decoration: InputDecoration(
                filled: true,
                fillColor: Colors.grey[200],
                border: OutlineInputBorder(
                  borderSide: const BorderSide(
                    color: Colors.grey,
                  ),
                  borderRadius: BorderRadius.circular(8.0),
                ),
                contentPadding: const EdgeInsets.symmetric(
                    vertical: 12.0, horizontal: 16.0),
                hintText: "$label not available",
                isDense: true,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRectifiedImages(List<dynamic> rectifiedImages) {
    const String baseUrl = "http://157.245.102.113:8069";
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "Images",
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 18.0,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 8.0),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: rectifiedImages.map((img) {
              final map = img as Map<String, dynamic>;
              final urlPath = (map['url'] ?? '').toString();
              final fullUrl =
                  urlPath.startsWith('http') ? urlPath : '$baseUrl$urlPath';

              return GestureDetector(
                onTap: () {
                  showDialog(
                    context: context,
                    builder: (_) => Dialog(
                      insetPadding: EdgeInsets.zero,
                      backgroundColor: Colors.black,
                      child: Stack(
                        children: [
                          InteractiveViewer(
                            child: Center(
                              child: Image.network(
                                fullUrl,
                                fit: BoxFit.contain,
                                loadingBuilder: (context, child, progress) {
                                  if (progress == null) return child;
                                  return const Center(
                                    child: CircularProgressIndicator(
                                        color: Colors.white),
                                  );
                                },
                                errorBuilder: (_, __, ___) => const Center(
                                  child: Icon(Icons.broken_image,
                                      color: Colors.white, size: 60),
                                ),
                              ),
                            ),
                          ),
                          Positioned(
                            top: 40,
                            right: 20,
                            child: IconButton(
                              icon: const Icon(Icons.close,
                                  color: Colors.white, size: 30),
                              onPressed: () => Navigator.pop(context),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8.0),
                  child: Image.network(
                    fullUrl,
                    height: 120,
                    width: 120,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) => Container(
                      height: 120,
                      width: 120,
                      color: Colors.grey[300],
                      child: const Icon(Icons.broken_image, color: Colors.grey),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day}-${date.month}-${date.year}';
  }
}















































// import 'dart:convert';
// import 'dart:typed_data';
// import 'package:flutter/material.dart';
// import 'package:flutter_speed_dial/flutter_speed_dial.dart';
// import 'package:get/get.dart';
// import 'package:image_picker/image_picker.dart';
// import 'package:path_provider/path_provider.dart';
// import 'dart:io';
// import 'package:venkatesh_buildcon_app/Api/Repo/project_repo.dart';
// import 'package:venkatesh_buildcon_app/Api/ResponseModel/GenerateNcResponseModel/fetch_allnc_data_model.dart';
// import 'package:venkatesh_buildcon_app/Api/ResponseModel/GenerateNcResponseModel/generate_nc_close_state_model.dart';
// import 'package:venkatesh_buildcon_app/Api/ResponseModel/notification_res_model.dart';
// import 'package:venkatesh_buildcon_app/Api/Services/base_service.dart';
// import 'package:venkatesh_buildcon_app/View/Screen/BottomBarScreen/Dashboard/GenerateNc/generate_nc_details_screen.dart';
// import 'package:venkatesh_buildcon_app/View/Utils/app_layout.dart';
// import 'package:venkatesh_buildcon_app/View/Utils/extension.dart';
// import 'package:venkatesh_buildcon_app/View/Widgets/app_bar.dart';
// import 'package:shared_preferences/shared_preferences.dart';
// import 'package:image_painter/image_painter.dart';
// import 'package:venkatesh_buildcon_app/View/Screen/BottomBarScreen/Dashboard/GenerateNc/nc_image_capture_screen.dart';

// class GenerateNcCompleteDetailsScreen extends StatefulWidget {
//   final String? projectId;
//   final String? towerId;
//   final String? floorId;
//   final String? flatId;
//   final String? projectResponsible;
//   final String? flagCategory;
//   final String? activityId;
//   final String? activityTypeId;
//   final String? checklistLineId;
//   final String? initialDescription;
//   final List<dynamic>? rectifiedImage;
//   final DateTime? projectCreateDate;
//   int? ncId;
//   final String? customChecklistItem;
//   final String? overallRemarks;
//   final List<dynamic>? closeImage;
//   final List<dynamic>? images;

//   GenerateNcCompleteDetailsScreen({
//     super.key,
//     this.projectId,
//     this.towerId,
//     this.floorId,
//     this.flatId,
//     this.flagCategory,
//     this.activityId,
//     this.activityTypeId,
//     this.checklistLineId,
//     this.initialDescription,
//     this.rectifiedImage,
//     this.projectCreateDate,
//     this.ncId,
//     this.projectResponsible,
//     this.customChecklistItem,
//     this.overallRemarks,
//     this.closeImage,
//     this.images,
//   });

//   @override
//   State<GenerateNcCompleteDetailsScreen> createState() =>
//       _GenerateNcCompleteDetailsScreenState();
// }

// class _GenerateNcCompleteDetailsScreenState
//     extends State<GenerateNcCompleteDetailsScreen> {
//   String state = "open";
//   bool isFormSubmitted = false;
//   bool isLoading = false; 
  
//   List<File> closeImages = [];

//   //String? closeImageUrl;
//   String? overallRemark;
//   final TextEditingController _descriptionController = TextEditingController();

//   final ImagePicker _picker = ImagePicker();
//   int? ncId;

//   @override
//   void initState() {
//     super.initState();
//     _loadState();
//     overallRemark = widget.overallRemarks;
//     //_descriptionController.text = widget.initialDescription ?? '';
//   }

//   Future<void> _loadState() async {
//     if (widget.ncId == null) return;

//     SharedPreferences prefs = await SharedPreferences.getInstance();

//     setState(() {
//       state = prefs.getString('nc_state_${widget.ncId}') ?? "open";
//       isFormSubmitted = state == "done";
//     });

//     final directory = await getApplicationDocumentsDirectory();
//     final String path = '${directory.path}/close_image_${widget.ncId}.png';
//     final File imageFile = File(path);
//     if (await imageFile.exists()) {
//       setState(() {
//         closeImages = [imageFile];
//       });
//     }

//     // final savedDescription =
//     //     prefs.getString('overall_remarks_${widget.ncId}');
//     // if (savedDescription != null && savedDescription.isNotEmpty) {
//     //   setState(() {
//     //     overallRemark = savedDescription;
//     //     isFormSubmitted = true;
//     //   });
//     // }
//     final savedRemark = prefs.getString('overall_remarks_${widget.ncId}');
//     if (savedRemark != null && savedRemark.isNotEmpty) {
//       setState(() {
//         overallRemark = savedRemark;
//       });
//     }
//   }

//   Future<void> _saveState(String newState) async {
//     if (widget.ncId == null) return;
//     SharedPreferences prefs = await SharedPreferences.getInstance();
//     await prefs.setString('nc_state_${widget.ncId}', newState);
//   }

//   // Future<void> _saveImageLocally(File image) async {
//   //   final directory = await getApplicationDocumentsDirectory();
//   //   final String path = '${directory.path}/close_image_${widget.ncId}.png';
//   //   await image.copy(path);
//   // }

//   // Updated _pickImage method with pen remark functionality 25/11
//   // Future<void> _pickImage(ImageSource source) async {
//   //   final XFile? pickedFile = await _picker.pickImage(source: source);

//   //   if (pickedFile != null) {
//   //     final File originalImage = File(pickedFile.path);

//   //     // Open pen remark editor
//   //     final File? editedImage = await _openPenRemarkEditor(originalImage);

//   //     if (editedImage != null) {
//   //       setState(() {
//   //         closeImage = editedImage;
//   //       });
//   //     }
//   //   }
//   // }

//   // Pen Remark Editor Function 25/11
//   // Future<File?> _openPenRemarkEditor(File imageFile) async {
//   //   final GlobalKey<ImagePainterState> painterKey =
//   //       GlobalKey<ImagePainterState>();

//   //   return await showDialog<File?>(
//   //     context: context,
//   //     builder: (context) {
//   //       return Dialog(
//   //         insetPadding: const EdgeInsets.all(10),
//   //         backgroundColor: Colors.white,
//   //         child: Column(
//   //           children: [
//   //             // Top Bar with Cancel & Done buttons
//   //             Padding(
//   //               padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
//   //               child: Row(
//   //                 mainAxisAlignment: MainAxisAlignment.spaceBetween,
//   //                 children: [
//   //                   TextButton(
//   //                     onPressed: () => Navigator.pop(context),
//   //                     child: const Text("Cancel",
//   //                         style: TextStyle(color: Colors.red)),
//   //                   ),
//   //                   const Text(
//   //                     "Pen Remark",
//   //                     style: TextStyle(
//   //                       fontSize: 18,
//   //                       fontWeight: FontWeight.bold,
//   //                       color: Colors.black87,
//   //                     ),
//   //                   ),
//   //                   TextButton(
//   //                     onPressed: () async {
//   //                       try {
//   //                         // Export the edited image with drawing
//   //                         final imageBytes =
//   //                             await painterKey.currentState?.exportImage();

//   //                         if (imageBytes != null) {
//   //                           final directory =
//   //                               await getApplicationDocumentsDirectory();
//   //                           final String filePath =
//   //                               '${directory.path}/close_edited_${DateTime.now().millisecondsSinceEpoch}.png';
//   //                           final File editedFile = File(filePath);
//   //                           await editedFile.writeAsBytes(imageBytes);
//   //                           Navigator.pop(context, editedFile);
//   //                         } else {
//   //                           Navigator.pop(context, imageFile); // fallback
//   //                         }
//   //                       } catch (e) {
//   //                         debugPrint("⚠️ Error exporting image: $e");
//   //                         Navigator.pop(context, imageFile);
//   //                       }
//   //                     },
//   //                     child: const Text("Save",
//   //                         style: TextStyle(color: Colors.blue)),
//   //                   ),
//   //                 ],
//   //               ),
//   //             ),

//   //             // Drawing Area
//   //             Expanded(
//   //               child: ImagePainter.file(
//   //                 imageFile,
//   //                 key: painterKey,
//   //                 scalable: true,
//   //                 initialPaintMode: PaintMode.freeStyle,
//   //                 initialStrokeWidth: 2,
//   //                 colors: [Colors.red, Colors.black, Colors.blue, Colors.green],
//   //               ),
//   //             ),
//   //           ],
//   //         ),
//   //       );
//   //     },
//   //   );
//   // }

//   // View image in full screen 25/11
//   // void _viewImageFullScreen(File imageFile) {
//   //   showDialog(
//   //     context: context,
//   //     builder: (_) => Dialog(
//   //       insetPadding: EdgeInsets.zero,
//   //       backgroundColor: Colors.black,
//   //       child: Stack(
//   //         children: [
//   //           InteractiveViewer(
//   //             child: Center(
//   //               child: Image.file(
//   //                 imageFile,
//   //                 fit: BoxFit.contain,
//   //               ),
//   //             ),
//   //           ),
//   //           Positioned(
//   //             top: 40,
//   //             right: 20,
//   //             child: IconButton(
//   //               icon: const Icon(Icons.close, color: Colors.white, size: 30),
//   //               onPressed: () => Navigator.pop(context),
//   //             ),
//   //           ),
//   //         ],
//   //       ),
//   //     ),
//   //   );
//   // }

//   // Future<String?> _uploadImage() async {
//   //   if (closeImage == null) return null;

//   //   try {
//   //     Uint8List imageBytes = await closeImage!.readAsBytes();
//   //     String base64Image = base64Encode(imageBytes);
//   //     return 'data:image/jpeg;base64, $base64Image';
//   //   } catch (e) {
//   //     throw Exception(
//   //       "Failed to upload image: $e",
//   //     );
//   //   }
//   // }

//   void _showSnackbar(String message, {bool isSuccess = true}) {
//     if (isSuccess) {
//       successSnackBar("Success", message);
//     } else {
//       errorSnackBar("Error", message);
//     }
//   }

//   Future<void> _submitForm() async {
//     if (overallRemark == null || overallRemark!.isEmpty) {
//       _showSnackbar("Description is required.", isSuccess: false);
//       return;
//     }
//     // if (closeImages == null) {
//     //   _showSnackbar("Close image is required.", isSuccess: false);
//     //   return;
//     // }
//     if (closeImages.isEmpty) {
//       _showSnackbar("Close image is required.", isSuccess: false);
//       return;
//     }

//     setState(() {
//       isLoading = true;
//     });
// //

//     try {
//       //String? base64Image = await _uploadImage();
//       List<String> encodedImages = [];

//       for (File img in closeImages) {
//         Uint8List bytes = await img.readAsBytes();
//         encodedImages.add("data:image/jpeg;base64,${base64Encode(bytes)}");
//       }
// // body['image'] = encodedImages;
//       Map<String, dynamic> body = {
//         'nc_id': widget.ncId,
//         'status': state,
//         'overall_remarks': overallRemark,
//         //'image': base64Image ?? '',
//         'image': encodedImages,
//       };

//       var response =
//           await ProjectRepo().closencstateRepo(widget.ncId as int, map: body);

//       if (response is GenerateNcCloseStateResponseModel) {
//         if (response.status == 'success') {
//           _showSnackbar("NC closed successfully!");
//           setState(() {
//             state = "done";
//             isFormSubmitted = true;
//             isLoading = false; // ✅ Hide loading 17/11
//           });
//           _saveState("done");
//           // _saveImageLocally(closeImages!);

//           SharedPreferences prefs = await SharedPreferences.getInstance();
//           await prefs.setString(
//               'overall_remarks_${widget.ncId}', overallRemark!);

          
//           // FETCH UPDATED NC FROM BACKEND (VERY IMPORTANT)
//           var updatedNcList = await ProjectRepo().ncfetchalldataRepo();

// // Find the NC that was just updated
//           var updatedNc = updatedNcList.fetchNcData
//               .firstWhere((e) => e.ncId == widget.ncId);

// // NOW NAVIGATE WITH UPDATED DATA
//           Navigator.pushReplacement(
//             context,
//             MaterialPageRoute(
//               builder: (context) => GenerateNcCompleteDetailsScreen(
//                 ncId: updatedNc.ncId,
//                 projectId: updatedNc.projectInfoName,
//                 towerId: updatedNc.projectTowerName,
//                 floorId: updatedNc.projectFloorName,
//                 flatId: updatedNc.projectFlatsName,
//                 activityId: updatedNc.projectActivityName,
//                 activityTypeId: updatedNc.projectActTypeName,
//                 checklistLineId: updatedNc.projectCheckLineName,
//                 initialDescription: updatedNc.description,
//                 rectifiedImage: updatedNc.rectifiedImages,
//                 projectCreateDate: updatedNc.projectCreateDate,
//                 projectResponsible: updatedNc.projectResponsible,
//                 customChecklistItem: updatedNc.customChecklistItem,
//                 flagCategory: updatedNc.flagCategory,

//                 //
//                 overallRemarks: updatedNc.overallRemarks,
//                 closeImage: updatedNc.closeImage,
//               ),
//             ),
//           );
// //==========================>
//         } else {
          
//           setState(() {
//             isLoading = false; // ✅ Hide loading
//           });
//           //
//           _showSnackbar(response.message ?? "Failed to submit form.",
//               isSuccess: false);
//         }
//       } else {
        
//         debugPrint("Response type: ${response.runtimeType}");
//         _showSnackbar("NC closed successfully!");
//         setState(() {
//           state = "done";
//           isFormSubmitted = true;
         
//           isLoading = false; 
//         });
//         _saveState("done");
//         //  _saveImageLocally(closeImages!);

//         SharedPreferences prefs = await SharedPreferences.getInstance();
//         await prefs.setString('overall_remarks_${widget.ncId}', overallRemark!);

//         Navigator.pushReplacement(
//           context,
//           MaterialPageRoute(
//             builder: (context) => GenerateNcDetailsScreen(),
//           ),
//         );
//       }
//     } catch (e) {
//       debugPrint("Error in _submitForm: $e");

      
//       if (e.toString().contains('Connection closed while receiving data') ||
//           e.toString().contains('ClientException')) {
        
//         _showSnackbar("NC closed successfully!");
//         setState(() {
//           state = "done";
//           isFormSubmitted = true;
          
//           isLoading = false; 
//         });
//         _saveState("done");
//         // _saveImageLocally(closeImages!);

//         SharedPreferences prefs = await SharedPreferences.getInstance();
//         await prefs.setString('overall_remarks_${widget.ncId}', overallRemark!);

//         Navigator.pushReplacement(
//           context,
//           MaterialPageRoute(
//             builder: (context) => GenerateNcDetailsScreen(),
//           ),
//         );
//       } else {
//         //17/11
//         setState(() {
//           isLoading = false; // ✅ Hide loading
//         });
//         //
//         // Actual error occurred
//         _showSnackbar("Failed to submit form: ${e.toString()}",
//             isSuccess: false);
//       }
//     }
//   }
// //===========================>

//   void _toggleState() {
//     if (state == "done") {
//       _showSnackbar("Cannot change state after submission.", isSuccess: false);
//       return;
//     }

//     setState(() {
//       if (state == "open") {
//         state = "close";
//       } else if (state == "close") {
//         state = "open";
//       }
//     });
//     _saveState(state);
//   }

//   @override
//   Widget build(BuildContext context) {
//     double h = MediaQuery.of(context).size.height;
//     double w = MediaQuery.of(context).size.width;

    

//     return Stack(
//       children: [
//         Scaffold(
//           //
//           appBar: AppBarWidget(
//             title: widget.flagCategory?.boldRobotoTextStyle(fontSize: 20),
//           ),
//           body: SingleChildScrollView(
//             padding: const EdgeInsets.all(16.0),
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 _buildDetailRow(
//                     "Date",
//                     widget.projectCreateDate != null
//                         ? _formatDate(widget.projectCreateDate!)
//                         : "Not Provided"),
//                 _buildDetailRow("Flag Category", widget.flagCategory),
//                 _buildDetailRow(
//                     "Project Responsible", widget.projectResponsible),
//                 _buildDetailRow("Project Name", widget.projectId),
//                 _buildDetailRow("Tower Name", widget.towerId),
//                 _buildDetailRow("Floor", widget.floorId ?? "No Floor Data"),
//                 _buildDetailRow("Flat", widget.flatId ?? "No Flat Data"),
//                 _buildDetailRow("Activity", widget.activityId),
//                 _buildDetailRow("Activity Type", widget.activityTypeId),
//                 _buildDetailRow("Checklist Line", widget.checklistLineId),
//                 _buildDetailRow("Custom Checklist",
//                     widget.customChecklistItem ?? "Not Provided"),
//                 _buildDetailRow("Description", widget.initialDescription),
//                 (widget.rectifiedImage != null &&
//                         widget.rectifiedImage!.isNotEmpty)
//                     ? _buildRectifiedImages(widget.rectifiedImage!)
//                     : _buildDetailRow("Image", null),
//                 //OLD LOGIC

//                 // if (isFormSubmitted) ...[
//                 //   _buildImageDisplay("Close Image", closeImage),
//                 // ] else ...[
//                 //   TextField(
//                 //     maxLines: 2,
//                 //     decoration: InputDecoration(
//                 //       //labelText: "Close Description",
//                 //       labelText: "Overall Remark",
//                 //       border: OutlineInputBorder(),
//                 //     ),
//                 //     onChanged: (value) => overallRemark = value,
//                 //   ),
//                 //   const SizedBox(height: 20),
//                 //   _buildImagePicker("Close Image", closeImage),
//                 // ],
//                 //=============
//                 //25/11
//                 // if (isFormSubmitted) ...[
//                 //   // _buildImageDisplay("Close Image", closeImages),
//                 //   Column(
//                 //     crossAxisAlignment: CrossAxisAlignment.start,
//                 //     children: [
//                 //       Text("Close Images",
//                 //           style: TextStyle(
//                 //               fontSize: 18, fontWeight: FontWeight.bold)),
//                 //       SizedBox(height: 10),
//                 //       Wrap(
//                 //         spacing: 12,
//                 //         runSpacing: 12,
//                 //         children: closeImages.map((img) {
//                 //           return GestureDetector(
//                 //             onTap: () => showDialog(
//                 //               context: context,
//                 //               builder: (_) => Dialog(
//                 //                 backgroundColor: Colors.black,
//                 //                 child:
//                 //                     InteractiveViewer(child: Image.file(img)),
//                 //               ),
//                 //             ),
//                 //             child: Container(
//                 //               width: 120,
//                 //               height: 120,
//                 //               decoration: BoxDecoration(
//                 //                 borderRadius: BorderRadius.circular(10),
//                 //                 image: DecorationImage(
//                 //                   image: FileImage(img),
//                 //                   fit: BoxFit.cover,
//                 //                 ),
//                 //               ),
//                 //             ),
//                 //           );
//                 //         }).toList(),
//                 //       ),
//                 //     ],
//                 //   ),

//                 //   if (overallRemark != null && overallRemark!.isNotEmpty)
//                 //     _buildDetailRow("Overall Remark", overallRemark),
//                 // ]
//                 if (isFormSubmitted) ...[
//                   if (widget.closeImage != null &&
//                       widget.closeImage!.isNotEmpty)
//                     _buildBackendCloseImages(widget.closeImage!),
//                   // if (isFormSubmitted && finalCloseImages.isNotEmpty)
//                   //   _buildBackendCloseImages(finalCloseImages),

//                   ///==============
//                   if (overallRemark != null && overallRemark!.isNotEmpty)
//                     _buildDetailRow("Overall Remark", overallRemark),
//                 ] else ...[
//                   TextField(
//                     maxLines: 2,
//                     decoration: InputDecoration(
//                       labelText: "Overall Remark",
//                       border: OutlineInputBorder(),
//                     ),
//                     onChanged: (value) => overallRemark = value,
//                   ),
//                   const SizedBox(height: 20),
//                   NcImageCaptureWidget(
//                     initialImages: closeImages,
//                     onImagesUpdated: (updatedList) {
//                       setState(() {
//                         closeImages = updatedList;
//                       });
//                     },
//                   ),
//                 ],

//                 //===================>
//                 // if (state == "close") ...[
//                 //   if (isFormSubmitted) ...[
//                 //     _buildDetailRow("Overall Remark", overallRemark),
//                 //   ]

//                 // ],

//                 //25/11
//                 // if (overallRemark != null && overallRemark!.isNotEmpty)
//                 //   _buildDetailRow("Overall Remark", overallRemark),
//               ],
//             ),
//           ),
//           floatingActionButton: isFormSubmitted
//               ? null
//               : SpeedDial(
//                   icon: state == "open" ? Icons.open_in_new : Icons.close,
//                   backgroundColor: Colors.green,
//                   children: [
//                     SpeedDialChild(
//                       label: 'Open',
//                       onTap: () {
//                         _toggleState();
//                         _showSnackbar("State changed to Open.");
//                       },
//                     ),
//                     SpeedDialChild(
//                       label: 'Close',
//                       onTap: () {
//                         if (state == "close") _submitForm();
//                       },
//                     ),
//                   ],
//                 ),
//           // ); Scaffold previous
//         ),
//         if (isLoading)
//           Positioned(
//             bottom: 0,
//             left: 0,
//             right: 0,
//             child: Container(
//               padding: const EdgeInsets.all(16.0),
//               decoration: BoxDecoration(
//                 color: Colors.white,
//                 boxShadow: [
//                   BoxShadow(
//                     color: Colors.black.withOpacity(0.2),
//                     blurRadius: 8,
//                     offset: const Offset(0, -2),
//                   ),
//                 ],
//               ),
//               child: Row(
//                 mainAxisAlignment: MainAxisAlignment.center,
//                 children: [
//                   CircularProgressIndicator(
//                     valueColor: AlwaysStoppedAnimation<Color>(Colors.black),
//                     strokeWidth: 3,
//                   ),
//                 ],
//               ),
//             ),
//           ),
//       ],
//     );
//   }

// //Fetch close image from backend 25/11
//   Widget _buildBackendCloseImages(List<dynamic> closeImages) {
//     const String baseUrl = "http://157.245.102.113:8069";

//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Text("Close Images",
//             style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
//         SizedBox(height: 10),
//         Wrap(
//           spacing: 12,
//           runSpacing: 12,
//           children: closeImages.map((img) {
//             final urlPath = img["url"] ?? "";
//             final fullUrl =
//                 urlPath.startsWith("http") ? urlPath : "$baseUrl$urlPath";

//             return GestureDetector(
//               onTap: () => showDialog(
//                 context: context,
//                 builder: (_) => Dialog(
//                   backgroundColor: Colors.black,
//                   insetPadding: EdgeInsets.zero,
//                   child: InteractiveViewer(
//                     child: Image.network(
//                       fullUrl,
//                       fit: BoxFit.contain,
//                     ),
//                   ),
//                 ),
//               ),
//               child: Container(
//                 width: 120,
//                 height: 120,
//                 decoration: BoxDecoration(
//                   borderRadius: BorderRadius.circular(10),
//                   image: DecorationImage(
//                     image: NetworkImage(fullUrl),
//                     fit: BoxFit.cover,
//                   ),
//                 ),
//               ),
//             );
//           }).toList(),
//         ),
//       ],
//     );
//   }

//   // Widget _buildBackendCloseImages(List<CloseImageModel> closeImages) {
//   //   const String baseUrl = "http://157.245.102.113:8069";

//   //   return Column(
//   //     crossAxisAlignment: CrossAxisAlignment.start,
//   //     children: [
//   //       Text("Close Images",
//   //           style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
//   //       SizedBox(height: 10),
//   //       Wrap(
//   //         spacing: 12,
//   //         runSpacing: 12,
//   //         children: closeImages.map((CloseImageModel img) {
//   //           final fullUrl =
//   //               img.url.startsWith("http") ? img.url : "$baseUrl${img.url}";

//   //           return GestureDetector(
//   //             onTap: () => showDialog(
//   //               context: context,
//   //               builder: (_) => Dialog(
//   //                 backgroundColor: Colors.black,
//   //                 insetPadding: EdgeInsets.zero,
//   //                 child: InteractiveViewer(
//   //                   child: Image.network(
//   //                     fullUrl,
//   //                     fit: BoxFit.contain,
//   //                   ),
//   //                 ),
//   //               ),
//   //             ),
//   //             child: Container(
//   //               width: 120,
//   //               height: 120,
//   //               decoration: BoxDecoration(
//   //                 borderRadius: BorderRadius.circular(10),
//   //                 image: DecorationImage(
//   //                   image: NetworkImage(fullUrl),
//   //                   fit: BoxFit.cover,
//   //                 ),
//   //               ),
//   //             ),
//   //           );
//   //         }).toList(),
//   //       ),
//   //     ],
//   //   );
//   // }

//   // Widget _buildImageDisplay(String label, File? imageFile) {
//   //   if (imageFile == null) return const Text("No image available.");
//   //   return Padding(
//   //     padding: const EdgeInsets.symmetric(vertical: 12.0),
//   //     child: Column(
//   //       crossAxisAlignment: CrossAxisAlignment.start,
//   //       children: [
//   //         Text(
//   //           label,
//   //           style: const TextStyle(
//   //             fontWeight: FontWeight.bold,
//   //             fontSize: 18.0,
//   //             color: Colors.black87,
//   //           ),
//   //         ),
//   //         const SizedBox(height: 4.0),
//   //         GestureDetector(
//   //           onTap: () => _viewImageFullScreen(imageFile),
//   //           child: Container(
//   //             height: 200,
//   //             width: double.infinity,
//   //             decoration: BoxDecoration(
//   //               borderRadius: BorderRadius.circular(8.0),
//   //               border: Border.all(color: Colors.grey[400]!),
//   //             ),
//   //             child: ClipRRect(
//   //               borderRadius: BorderRadius.circular(8.0),
//   //               child: Image.file(
//   //                 imageFile,
//   //                 fit: BoxFit.cover,
//   //               ),
//   //             ),
//   //           ),
//   //         ),
//   //       ],
//   //     ),
//   //   );
//   // }

//   // Widget _buildImagePicker(String label, File? imageFile) {
//   //   return Column(
//   //     crossAxisAlignment: CrossAxisAlignment.start,
//   //     children: [
//   //       Text(label, style: const TextStyle(fontWeight: FontWeight.bold)),
//   //       const SizedBox(height: 8),

//   //       //ADD DELETE ICON FOR CLOSE IMAGE 17/11
//   //       if (imageFile != null)
//   //         Stack(
//   //           children: [
//   //             GestureDetector(
//   //               onTap: () => _viewImageFullScreen(imageFile),
//   //               child: Container(
//   //                 height: 200,
//   //                 width: double.infinity,
//   //                 decoration: BoxDecoration(
//   //                   borderRadius: BorderRadius.circular(12.0),
//   //                   border: Border.all(color: Colors.grey[400]!),
//   //                   boxShadow: [
//   //                     BoxShadow(
//   //                       color: Colors.grey.withOpacity(0.3),
//   //                       blurRadius: 5,
//   //                       offset: const Offset(0, 3),
//   //                     ),
//   //                   ],
//   //                 ),
//   //                 child: ClipRRect(
//   //                   borderRadius: BorderRadius.circular(12.0),
//   //                   child: Image.file(
//   //                     imageFile,
//   //                     fit: BoxFit.cover,
//   //                   ),
//   //                 ),
//   //               ),
//   //             ),

//   //             // 🟥 Delete Icon (top-right corner)
//   //             Positioned(
//   //               right: 10,
//   //               top: 10,
//   //               child: GestureDetector(
//   //                 onTap: () {
//   //                   setState(() {
//   //                     closeImage = null; // Remove the image
//   //                   });
//   //                   _showSnackbar("Close image deleted.", isSuccess: true);
//   //                 },
//   //                 child: CircleAvatar(
//   //                   radius: 16,
//   //                   backgroundColor: Colors.redAccent,
//   //                   child:
//   //                       const Icon(Icons.close, color: Colors.white, size: 18),
//   //                 ),
//   //               ),
//   //             ),
//   //           ],
//   //         ),
//   //       //=============>
//   //       if (imageFile == null) const Text("No image selected."),
//   //       const SizedBox(height: 8),
//   //       Row(
//   //         children: [
//   //           ElevatedButton(
//   //             onPressed: () => _pickImage(ImageSource.camera),
//   //             style: ElevatedButton.styleFrom(
//   //               backgroundColor: Colors.black54,
//   //             ),
//   //             child: const Text(
//   //               "Capture",
//   //               style: TextStyle(color: Colors.white),
//   //             ),
//   //           ),
//   //           const SizedBox(width: 8),
//   //           ElevatedButton(
//   //             onPressed: () => _pickImage(ImageSource.gallery),
//   //             style: ElevatedButton.styleFrom(
//   //               backgroundColor: Colors.black54,
//   //             ),
//   //             child: const Text(
//   //               "Select",
//   //               style: TextStyle(color: Colors.white),
//   //             ),
//   //           ),
//   //         ],
//   //       ),
//   //     ],
//   //   );
//   // }

//   Widget _buildDetailRow(String label, String? value) {
//     if (label == "Image" && value != null && value.isNotEmpty) {
//       try {
//         Uint8List decodedImage = base64Decode(value);
//         return Padding(
//           padding: const EdgeInsets.symmetric(vertical: 12.0),
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               Text(
//                 label,
//                 style: const TextStyle(
//                   fontWeight: FontWeight.bold,
//                   fontSize: 18.0,
//                   color: Colors.black87,
//                 ),
//               ),
//               const SizedBox(height: 4.0),
//               Container(
//                 height: 200,
//                 width: double.infinity,
//                 decoration: BoxDecoration(
//                   borderRadius: BorderRadius.circular(8.0),
//                   border: Border.all(color: Colors.grey[400]!),
//                 ),
//                 child: ClipRRect(
//                   borderRadius: BorderRadius.circular(8.0),
//                   child: Image.memory(
//                     decodedImage,
//                     fit: BoxFit.cover,
//                   ),
//                 ),
//               ),
//             ],
//           ),
//         );
//       } catch (e) {
//         return Padding(
//           padding: const EdgeInsets.symmetric(vertical: 12.0),
//           child: Text(
//             "No image.",
//             style: TextStyle(color: Colors.black, fontSize: 16.0),
//           ),
//         );
//       }
//     } else if (label == "Close Image" && value != null && value.isNotEmpty) {
//       try {
//         Uint8List decodedImage = base64Decode(value);
//         return Padding(
//           padding: const EdgeInsets.symmetric(vertical: 12.0),
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               Text(
//                 label,
//                 style: const TextStyle(
//                   fontWeight: FontWeight.bold,
//                   fontSize: 18.0,
//                   color: Colors.black87,
//                 ),
//               ),
//               const SizedBox(height: 4.0),
//               Container(
//                 height: 200,
//                 width: double.infinity,
//                 decoration: BoxDecoration(
//                   borderRadius: BorderRadius.circular(8.0),
//                   border: Border.all(color: Colors.grey[400]!),
//                 ),
//                 child: ClipRRect(
//                   borderRadius: BorderRadius.circular(8.0),
//                   child: Image.memory(
//                     decodedImage,
//                     fit: BoxFit.cover,
//                   ),
//                 ),
//               ),
//             ],
//           ),
//         );
//       } catch (e) {
//         return Padding(
//           padding: const EdgeInsets.symmetric(vertical: 12.0),
//           child: Text(
//             "Failed to load close image.",
//             style: TextStyle(color: Colors.red, fontSize: 16.0),
//           ),
//         );
//       }
//     }

//     return Padding(
//       padding: const EdgeInsets.symmetric(vertical: 12.0),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Text(
//             label,
//             style: const TextStyle(
//               fontWeight: FontWeight.bold,
//               fontSize: 18.0,
//               color: Colors.black87,
//             ),
//           ),
//           const SizedBox(height: 4.0),
//           Container(
//             width: double.infinity,
//             child: TextFormField(
//               initialValue: value ?? "Not Provided",
//               enabled: false,
//               maxLines: null,
//               style: const TextStyle(
//                 fontSize: 16.0,
//                 color: Colors.black54,
//               ),
//               decoration: InputDecoration(
//                 filled: true,
//                 fillColor: Colors.grey[200],
//                 border: OutlineInputBorder(
//                   borderSide: const BorderSide(
//                     color: Colors.grey,
//                   ),
//                   borderRadius: BorderRadius.circular(8.0),
//                 ),
//                 contentPadding: const EdgeInsets.symmetric(
//                     vertical: 12.0, horizontal: 16.0),
//                 hintText: "$label not available",
//                 isDense: true,
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildRectifiedImages(List<dynamic> rectifiedImages) {
//     const String baseUrl = "http://157.245.102.113:8069";
//     return Padding(
//       padding: const EdgeInsets.symmetric(vertical: 12.0),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           const Text(
//             "Images",
//             style: TextStyle(
//               fontWeight: FontWeight.bold,
//               fontSize: 18.0,
//               color: Colors.black87,
//             ),
//           ),
//           const SizedBox(height: 8.0),
//           Wrap(
//             spacing: 8,
//             runSpacing: 8,
//             children: rectifiedImages.map((img) {
//               final map = img as Map<String, dynamic>;
//               final urlPath = (map['url'] ?? '').toString();
//               final fullUrl =
//                   urlPath.startsWith('http') ? urlPath : '$baseUrl$urlPath';

//               return GestureDetector(
//                 onTap: () {
//                   showDialog(
//                     context: context,
//                     builder: (_) => Dialog(
//                       insetPadding: EdgeInsets.zero,
//                       backgroundColor: Colors.black,
//                       child: Stack(
//                         children: [
//                           InteractiveViewer(
//                             child: Center(
//                               child: Image.network(
//                                 fullUrl,
//                                 fit: BoxFit.contain,
//                                 loadingBuilder: (context, child, progress) {
//                                   if (progress == null) return child;
//                                   return const Center(
//                                     child: CircularProgressIndicator(
//                                         color: Colors.white),
//                                   );
//                                 },
//                                 errorBuilder: (_, __, ___) => const Center(
//                                   child: Icon(Icons.broken_image,
//                                       color: Colors.white, size: 60),
//                                 ),
//                               ),
//                             ),
//                           ),
//                           Positioned(
//                             top: 40,
//                             right: 20,
//                             child: IconButton(
//                               icon: const Icon(Icons.close,
//                                   color: Colors.white, size: 30),
//                               onPressed: () => Navigator.pop(context),
//                             ),
//                           ),
//                         ],
//                       ),
//                     ),
//                   );
//                 },
//                 child: ClipRRect(
//                   borderRadius: BorderRadius.circular(8.0),
//                   child: Image.network(
//                     fullUrl,
//                     height: 120,
//                     width: 120,
//                     fit: BoxFit.cover,
//                     errorBuilder: (context, error, stackTrace) => Container(
//                       height: 120,
//                       width: 120,
//                       color: Colors.grey[300],
//                       child: const Icon(Icons.broken_image, color: Colors.grey),
//                     ),
//                   ),
//                 ),
//               );
//             }).toList(),
//           ),
//         ],
//       ),
//     );
//   }

//   String _formatDate(DateTime date) {
//     return '${date.day}-${date.month}-${date.year}';
//   }
// }
