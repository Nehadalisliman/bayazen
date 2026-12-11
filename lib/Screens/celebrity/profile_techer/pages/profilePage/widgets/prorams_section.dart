// ignore_for_file: must_be_immutable

import 'package:e_learning/Controllers/browsing_controller.dart';
import 'package:e_learning/Controllers/celeb/celeb_controller.dart';
import 'package:e_learning/Screens/celebrity/profile_techer/core/constants/strings.dart';
import 'package:e_learning/Screens/celebrity/profile_techer/pages/profilePage/widgets/profile_section2_widgets.dart';
import 'package:e_learning/Screens/celebrity/profile_techer/pages/profilePage/widgets/profile_section5_items_view.dart';
import 'package:e_learning/Screens/celebrity/custom_switch_state.dart';
import 'package:e_learning/Screens/celebrity/store/story_profile.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../../../../core/shared_pref.dart';

class ProgramsSection extends StatelessWidget {
  final bool isBrowsing;
  final int? celebId;
  final String? userType;

  ProgramsSection({
    Key? key,
    this.isBrowsing = false,
    this.celebId,
    this.userType,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    CelebController? controller = Get.isRegistered<CelebController>()
        ? Get.find<CelebController>()
        : Get.put(CelebController());

    BrowsingController? celebBrowsingController = Get.isRegistered<BrowsingController>()
        ? Get.find<BrowsingController>()
        : Get.put(BrowsingController());

    List celebPrograms = isBrowsing
        ? (celebBrowsingController?.celebrityProgramData ?? [])
        : (controller?.celebrityProgramData ?? []);

    return Column(
      mainAxisAlignment: MainAxisAlignment.start,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (celebPrograms.isNotEmpty)
          Container(
            alignment: Alignment.centerRight,
            padding: const EdgeInsets.only(right: 10),
            child: CustomTextWidget(
              title: "برامج اكتشف مدينة بايزين",
              titleTextStyle: TextStyle(
                fontSize: 16.sp,
                fontWeight: FontWeight.bold,
                fontFamily: appFont,
              ),
            ),
          ),
        SizedBox(height: 10.sp),
        celebPrograms.isNotEmpty
            ? SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: celebPrograms.map((program) {
                    final pId = program.id is int ? program.id : int.tryParse(program.id.toString()) ?? 1;
                    if (isBrowsing && userType != 'celeb' && program.name == "مجلة بادئة القصص") {
                      return const SizedBox.shrink();
                    }
                    return Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 10.0),
                      child: ProgramSectionItem(
                        title: program.name ?? "لا يوجد اسم",
                        image: program.image ?? "",
                        onClick: () {
                          if (program.name == "مجلة بادئة القصص") {
                            Get.to(() => StoryProfile(
                                  isBrowsing: isBrowsing,
                                  celebId: celebId,
                                ));
                            return;
                          }
                          Get.to(() => CustomSwitchState(
                                isBrowsing: isBrowsing,
                                celebId: celebId,
                                programID: pId,
                                programTitle: program.name,
                              ));
                        },
                      ),
                    );
                  }).toList(),
                ),
              )
            : Padding(
                padding: const EdgeInsets.only(right: 10),
                child: Text(
                  "لا يوجد برامج مشارك فيها",
                  style: TextStyle(
                    fontSize: 12.sp,
                    color: Colors.grey,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
      ],
    );
  }
}
