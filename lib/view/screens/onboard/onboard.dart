import 'package:cash_on_board/utils/color_utils.dart';
import 'package:cash_on_board/utils/text_utils.dart';
import 'package:cash_on_board/view/screens/home/homescreen.dart';
import 'package:cash_on_board/view/screens/login/login.dart';
import 'package:cash_on_board/view/widgets/custom_button.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';



class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({Key? key}) : super(key: key);

  @override
  _OnboardingScreenState createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

 final List<Map<String, String>> onboardingData = [
  {
    'title': 'Earn Money with Ease',
    'description': 'Watch ads, complete simple tasks, and start earning real cash rewards today!',
    'image': 'images/earn.png',
  },
  {
    'title': 'Turn Time into Cash',
    'description': 'Every ad you watch brings you closer to exciting rewards. Your spare moments can now pay off!',
    'image': 'images/time.png',
  },
  {
    'title': 'Start Earning Today',
    'description': 'Join thousands of users cashing in on ads. Begin your journey to effortless earnings now!',
    'image': 'images/start.png',
  },
];
  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    var height = MediaQuery.of(context).size.height;
    var width = MediaQuery.of(context).size.width;
    return SafeArea(
      child: Scaffold(
        body: Container(
          decoration: const BoxDecoration(
            color: ColorUtils.bgcolor,
          ),
          child: SafeArea(
            child: Column(
              children: [
                Expanded(
                  child: PageView.builder(
                    controller: _pageController,
                    itemCount: onboardingData.length,
                    onPageChanged: (int page) {
                      setState(() {
                        _currentPage = page;
                      });
                    },
                    itemBuilder: (context, index) {
                      return OnboardingPage(
                        title: onboardingData[index]['title']!,
                        description: onboardingData[index]['description']!,
                        image: onboardingData[index]['image']!,
                      );
                    },
                  ),
                ),
                _buildPageIndicator(),
                _buildGetStartedButton(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPageIndicator() {
    var height = MediaQuery.of(context).size.height;
    var width = MediaQuery.of(context).size.width;
    return Padding(
      padding:  EdgeInsets.symmetric(vertical: height*0.02),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: List.generate(
          onboardingData.length,
          (index) => AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            margin: const EdgeInsets.symmetric(horizontal: 4.0),
          height: height * 0.01,
width: _currentPage == index ? width * 0.06 : width * 0.02,

            decoration: BoxDecoration(
              color: _currentPage == index ? ColorUtils.primaryBlue : ColorUtils.lightGrey,
              borderRadius: BorderRadius.circular(4.0),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildGetStartedButton() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 30.0),
     child: CustomButton(
        text: _currentPage == onboardingData.length - 1 ? 'Get Started' : 'Next',
        onPressed: () {
          if (_currentPage < onboardingData.length - 1) {
            _pageController.nextPage(
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeInOut,
            );
          } else {
            // Navigate to the main app or next screen
            Get.to(LoginScreen());
          }
        },
      )
      
   
    );
  }
}

class OnboardingPage extends StatelessWidget {
  final String title;
  final String description;
  final String image;

  const OnboardingPage({
    Key? key,
    required this.title,
    required this.description,
    required this.image,
  }) : super(key: key);

  @override

Widget build(BuildContext context) {
  var height = MediaQuery.of(context).size.height;
  var width = MediaQuery.of(context).size.width;

  return Padding(
    padding: EdgeInsets.symmetric(horizontal: width * 0.05),
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          height: height * 0.4,
          decoration: BoxDecoration(
            image: DecorationImage(
              image: AssetImage(image),
              fit: BoxFit.contain,
            ),
          ),
        ),
        SizedBox(height: height * 0.04),
        Text(
          title,
          style: TextThemeUtils.largeText(context),
          textAlign: TextAlign.center,
        ),
        SizedBox(height: height * 0.02),
        Text(
          description,
          style: TextThemeUtils.mediumText(context),
          textAlign: TextAlign.center,
        ),
      ],
    ),
  );
}

}