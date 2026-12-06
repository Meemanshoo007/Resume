import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:responsive_builder/responsive_builder.dart';
import 'package:resume_master5/presentation/layout/adaptive.dart';
import 'package:resume_master5/presentation/widgets/buttons/nimbus_button.dart';
import 'package:resume_master5/presentation/widgets/content_area.dart';
import 'package:resume_master5/presentation/widgets/nimbus_info_section.dart';
import 'package:resume_master5/presentation/widgets/project_item.dart';
import 'package:resume_master5/presentation/widgets/spaces.dart';
import 'package:resume_master5/values/colors.dart';
import 'package:resume_master5/values/data.dart';
import 'package:resume_master5/values/sizes.dart';
import 'package:resume_master5/values/strings.dart';
import 'package:visibility_detector/visibility_detector.dart';

const double kSpacing = 20.0;
const double kRunSpacing = 16.0;

class ProjectCategoryData {
  final String title;
  final int number;
  bool isSelected;

  ProjectCategoryData({
    required this.title,
    required this.number,
    this.isSelected = false,
  });
}

class ProjectsSection extends StatefulWidget {
  const ProjectsSection({super.key});

  @override
  State<ProjectsSection> createState() => _ProjectsSectionState();
}

class _ProjectsSectionState extends State<ProjectsSection>
    with SingleTickerProviderStateMixin {
  late AnimationController _projectController;
  late Animation<double> _projectScaleAnimation;
  List<List<ProjectData>> projects = [
    Data.allProjects,
    Data.branding,
    Data.healtheekDoc,
    Data.ntikpay,
    Data.eventBooking,
  ];
  late List<ProjectData> selectedProject;
  late List<ProjectCategoryData> projectCategories;

  @override
  void initState() {
    super.initState();
    selectedProject = projects[0];
    projectCategories = Data.projectCategories;
    _projectController = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );
    _projectScaleAnimation = Tween<double>(
      begin: 0,
      end: 1,
    ).animate(
      CurvedAnimation(
        parent: _projectController,
        curve: Curves.fastOutSlowIn,
      ),
    );
  }

  @override
  void dispose() {
    _projectController.dispose();
    super.dispose();
  }

  Future<void> _playProjectAnimation() async {
    try {
      await _projectController.forward().orCancel;
    } on TickerCanceled {
      // the animation got canceled, probably because it was disposed of
    }
  }

  @override
  Widget build(BuildContext context) {
    double screenWidth = widthOfScreen(context) - (getSidePadding(context) * 2);
    double contentAreaWidth = screenWidth;
    return VisibilityDetector(
      key: const Key('project-section-sm'),
      onVisibilityChanged: (visibilityInfo) {
        double visiblePercentage = visibilityInfo.visibleFraction * 100;
        if (visiblePercentage > 20) {
          _playProjectAnimation();
        }
      },
      child: ResponsiveBuilder(
        refinedBreakpoints: const RefinedBreakpoints(),
        builder: (context, sizingInformation) {
          double screenWidth = sizingInformation.screenSize.width;
          final _ProjectGridMetrics gridMetrics =
              _getGridMetrics(contentAreaWidth, screenWidth);
          if (screenWidth < (const RefinedBreakpoints().tabletLarge)) {
            return Container(
              padding:
                  EdgeInsets.symmetric(horizontal: getSidePadding(context)),
              child: ContentArea(
                width: contentAreaWidth,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildNimbusInfoSectionSm(),
                    SpaceH40(),
                    NimbusButton(
                      buttonTitle: StringConst.ALL_PROJECTS,
                      buttonColor: AppColors.primaryColor,
                      onPressed: () {},
                    ),
                    SpaceH40(),
                    Wrap(
                      spacing: kSpacing,
                      runSpacing: kRunSpacing,
                      children: _buildProjectCategories(projectCategories),
                    ),
                    SpaceH40(),
                    SizedBox(
                      width: contentAreaWidth,
                      child: Wrap(
                        alignment: gridMetrics.columns == 1
                            ? WrapAlignment.center
                            : WrapAlignment.start,
                        spacing: gridMetrics.spacing,
                        runSpacing: gridMetrics.spacing,
                        children: _buildProjects(
                          selectedProject,
                          cardWidth: gridMetrics.cardWidth,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          } else {
            return VisibilityDetector(
              key: const Key('project-section_lg'),
              onVisibilityChanged: (visibilityInfo) {
                double visiblePercentage = visibilityInfo.visibleFraction * 100;
                if (visiblePercentage > 40) {
                  _playProjectAnimation();
                }
              },
              child: Column(
                children: [
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: getSidePadding(context),
                    ),
                    child: ContentArea(
                      width: contentAreaWidth,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          ContentArea(
                            width: contentAreaWidth * 0.6,
                            child: _buildNimbusInfoSectionLg(),
                          ),
                          const Spacer(),
                          NimbusButton(
                            buttonTitle: StringConst.ALL_PROJECTS,
                            buttonColor: AppColors.primaryColor,
                            onPressed: () {},
                          ),
                        ],
                      ),
                    ),
                  ),
                  SpaceH40(),
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: getSidePadding(context),
                    ),
                    child: ContentArea(
                      width: contentAreaWidth,
                      child: Wrap(
                        spacing: gridMetrics.spacing,
                        runSpacing: gridMetrics.spacing,
                        children: _buildProjects(
                          selectedProject,
                          cardWidth: gridMetrics.cardWidth,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          }
        },
      ),
    );
  }

  Widget _buildNimbusInfoSectionSm() {
    return const NimbusInfoSection2(
      sectionTitle: StringConst.MY_WORKS,
      title1: StringConst.MEET_MY_PROJECTS,
      hasTitle2: false,
      body: StringConst.PROJECTS_DESC,
//      child: ,
    );
  }

  Widget _buildNimbusInfoSectionLg() {
    return NimbusInfoSection1(
      sectionTitle: StringConst.MY_WORKS,
      title1: StringConst.MEET_MY_PROJECTS,
      hasTitle2: false,
      body: StringConst.PROJECTS_DESC,
      child: Wrap(
        spacing: kSpacing,
        runSpacing: kRunSpacing,
        children: _buildProjectCategories(projectCategories),
      ),
    );
  }

  List<Widget> _buildProjectCategories(List<ProjectCategoryData> categories) {
    List<Widget> items = [];

    for (int index = 0; index < categories.length; index++) {
      items.add(
        ProjectCategory(
          title: categories[index].title,
          number: categories[index].number,
          isSelected: categories[index].isSelected,
          onTap: () => onProjectCategoryTap(index),
        ),
      );
    }
    return items;
  }

  _ProjectGridMetrics _getGridMetrics(
    double availableWidth,
    double screenWidth,
  ) {
    const RefinedBreakpoints breakpoints = RefinedBreakpoints();
    final int columns;
    final double spacing;
    final double maxCardWidth;

    if (screenWidth < 500) {
      columns = 1;
      spacing = 16.0;
      maxCardWidth = 300.0;
    } else if (screenWidth < breakpoints.tabletLarge) {
      columns = 2;
      spacing = 20.0;
      maxCardWidth = 300.0;
    } else if (screenWidth < 1200) {
      columns = 3;
      spacing = 24.0;
      maxCardWidth = 300.0;
    } else {
      columns = 4;
      spacing = 24.0;
      maxCardWidth = 310.0;
    }

    final double totalSpacing = spacing * (columns - 1);
    final double rawCardWidth = (availableWidth - totalSpacing) / columns;
    final double cardWidth = math.max(0.0, math.min(rawCardWidth, maxCardWidth));

    return _ProjectGridMetrics(
      columns: columns,
      spacing: spacing,
      cardWidth: cardWidth,
    );
  }

  List<Widget> _buildProjects(
    List<ProjectData> data, {
    required double cardWidth,
  }) {
    List<Widget> items = [];
    for (int index = 0; index < data.length; index++) {
      final double cardHeight = cardWidth / data[index].aspectRatio;
      final double bannerHeight =
          math.min(cardHeight, (cardHeight * 0.25).clamp(72.0, 120.0));
      items.add(
        ScaleTransition(
          scale: _projectScaleAnimation,
          child: ProjectItem(
            width: cardWidth,
            height: cardHeight,
            bannerHeight: bannerHeight,
            title: data[index].title,
            subtitle: data[index].category,
            imageUrl: data[index].projectCoverUrl,
          ),
        ),
      );
    }

    return items;
  }

  void onProjectCategoryTap(index) {
    _projectController.reset();
    changeCategorySelected(index);
    setState(() {
      selectedProject = projects[index];
      _playProjectAnimation();
    });
  }

  changeCategorySelected(int selectedIndex) {
    for (int index = 0; index < projectCategories.length; index++) {
      if (index == selectedIndex) {
        setState(() {
          projectCategories[selectedIndex].isSelected = true;
        });
      } else {
        projectCategories[index].isSelected = false;
      }
    }
  }
}

class _ProjectGridMetrics {
  final int columns;
  final double spacing;
  final double cardWidth;

  const _ProjectGridMetrics({
    required this.columns,
    required this.spacing,
    required this.cardWidth,
  });
}

class ProjectCategory extends StatefulWidget {
  const ProjectCategory({
    super.key,
    required this.title,
    required this.number,
    this.titleColor = AppColors.black,
    this.numberColor = Colors.transparent,
    this.hoverColor = AppColors.primaryColor,
    this.titleStyle,
    this.numberStyle,
    this.onTap,
    this.isSelected = false,
  });

  final String title;
  final Color titleColor;
  final Color numberColor;
  final TextStyle? titleStyle;
  final int number;
  final Color hoverColor;
  final TextStyle? numberStyle;
  final GestureTapCallback? onTap;
  final bool isSelected;

  @override
  State<ProjectCategory> createState() => _ProjectCategoryState();
}

class _ProjectCategoryState extends State<ProjectCategory>
    with SingleTickerProviderStateMixin {
  bool _isHovering = false;
  late AnimationController _controller;
  late Color color;

  @override
  void initState() {
    super.initState();
    color = widget.titleColor;
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 450),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    TextTheme textTheme = Theme.of(context).textTheme;
    return MouseRegion(
      onEnter: (e) => _mouseEnter(true),
      onExit: (e) => _mouseEnter(false),
      child: InkWell(
        onTap: widget.onTap,
        hoverColor: Colors.transparent,
        child: RichText(
          text: TextSpan(
            children: [
              TextSpan(
                text: widget.title,
                style: widget.titleStyle?.copyWith(
                      color: colorOfCategory(),
                    ) ??
                    textTheme.titleMedium?.copyWith(
                      fontSize: Sizes.TEXT_SIZE_16,
                      color: colorOfCategory(),
                    ),
              ),
              WidgetSpan(
                child: widget.isSelected
                    ? numberOfProjectItems()
                    : FadeTransition(
                        opacity: _controller.view,
                        child: numberOfProjectItems(),
                      ),
              )
            ],
          ),
        ),
      ),
    );
  }

  Widget numberOfProjectItems() {
    TextTheme textTheme = Theme.of(context).textTheme;

    return Transform.translate(
      offset: const Offset(2, -8),
      child: Text(
        "(${widget.number})",
        textScaleFactor: 0.7,
        style: widget.numberStyle?.copyWith(
              color: widget.hoverColor,
            ) ??
            textTheme.titleMedium?.copyWith(
              fontSize: Sizes.TEXT_SIZE_16,
              color: widget.hoverColor,
            ),
      ),
    );
  }

  void _mouseEnter(bool hovering) {
    setState(() {
      _isHovering = hovering;
    });
    if (hovering) {
      _controller.forward();
    } else {
      _controller.reverse();
    }
  }

  Color colorOfSuperScript() {
    if (_isHovering) {
      return widget.hoverColor;
    } else if (widget.isSelected) {
      return widget.hoverColor;
    } else {
      return widget.numberColor;
    }
  }

  Color colorOfCategory() {
    if (_isHovering) {
      return widget.hoverColor;
    } else if (widget.isSelected) {
      return widget.hoverColor;
    } else {
      return widget.titleColor;
    }
  }
}
