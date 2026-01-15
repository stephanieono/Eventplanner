import 'package:flutter/material.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';

class IntroPage extends StatefulWidget {
  const IntroPage({Key? key}) : super(key: key);

  @override
  State<IntroPage> createState() => _IntroPageState();
}

class _IntroPageState extends State<IntroPage> {
  PageController _controller = PageController();
  bool onLastPage = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          PageView(
            controller: _controller,
            onPageChanged: (index) {
              setState(() {
                onLastPage = (index == 2);
              });
            },
            children: [
              Container(
                color: Color(0xFFFFC0CB), // candy pink
                child: Image.asset('assets/images/sleep.png'),
              ),
              Container(
                color: Color(0xFFFFC0CB), // candy pink
                child: Image.asset('assets/images/exercise.png'),
              ),
              Container(
                color: Color(0xFFFFC0CB), // candy pink
                child: Image.asset('assets/images/workout.png'),
              ),
            ],
          ),
          Container(
            alignment: Alignment(0, 0.85),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                GestureDetector(
                  onTap: () {
                    Navigator.pushNamed(context, 'tasks');
                  },
                  child: Text('skip', style: TextStyle(color: Colors.grey)),
                ),
                SmoothPageIndicator(
                  controller: _controller,
                  count: 3,
                  effect: SwapEffect(
                    dotColor: Colors.blue,
                    activeDotColor: Colors.white,
                    type: SwapType.yRotation,
                  ),
                ),
                onLastPage
                    ? GestureDetector(
                        onTap: () {
                          Navigator.pushNamed(context, 'tasks');
                        },
                        child: Text(
                          'done',
                          style: TextStyle(color: Colors.grey),
                        ),
                      )
                    : GestureDetector(
                        onTap: () {
                          _controller.nextPage(
                            duration: Duration(milliseconds: 500),
                            curve: Curves.easeIn,
                          );
                        },
                        child: Icon(Icons.arrow_forward, color: Colors.grey),
                      ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
