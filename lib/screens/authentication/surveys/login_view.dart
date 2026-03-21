// import 'package:dio/dio.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter_easyloading/flutter_easyloading.dart';
// import 'package:flutter_screenutil/flutter_screenutil.dart';
// import 'package:fortegatecollect/screens/authentication/surveys/login_viewmodel.dart';
// import 'package:fortegatecollect/screens/home/home_view.dart';
// import 'package:stacked/stacked.dart';

// import 'dart:convert';
// import 'package:http/http.dart' as http;

// class LoginView extends StatefulWidget {
//   const LoginView({super.key});

//   @override
//   State<LoginView> createState() => _LoginViewState();
// }

// class _LoginViewState extends State<LoginView> {
//   @override
//   initState() {
//     super.initState();
//     setAppStage('Authentication');
//   }

//   String dropdownvalue = 'Ghana';

//   // List of items in our dropdown menu
//   var items = ['Ghana', 'Nigeria', 'Togo'];

//   final Dio _dio = Dio();

//   String _message = '';
//   bool _loading = false;

//   Future<void> authenticateUser(String username, String password) async {
//     setState(() {
//       _loading = true;
//       _message = '';
//     });

//     final url = 'http://136.244.77.140:4084/index.php?r=admin/remotecontrol';

//     final data = {
//       "method": "get_session_key",
//       "params": [username, password],
//       "id": "1",
//     };

//     try {
//       final response = await _dio.post(
//         url,
//         options: Options(headers: {"Content-Type": "application/json"}),
//         data: jsonEncode(data),
//       );

//       if (response.statusCode == 200) {
//         final responseData = response.data;

//         if (responseData['result'] != null) {
//           //                      Navigator.pushReplacement(
//           //                             // ignore: use_build_context_synchronously
//           //                             context, SizeTransition1(const HomeView()));
//           //                             void storeData() {
//           //                             cache.setValue(responseData['result']);
//           // }

//           setState(() {
//             _message =
//                 "✅ Login successful!\nSession Key:\n${responseData['result']}";
//           });
//         } else if (responseData['error'] != null) {
//           setState(() {
//             _message = "❌ Error: ${responseData['error']['message']}";
//           });
//         }
//       } else {
//         setState(() {
//           _message = "❌ Server error: ${response.statusCode}";
//         });
//       }
//     } catch (e) {
//       setState(() {
//         _message = "⚠️ Exception: $e";
//       });
//     } finally {
//       setState(() {
//         _loading = false;
//       });
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     return ViewModelBuilder<LoginViewModel>.reactive(
//       viewModelBuilder: () => LoginViewModel(),
//       builder: (context, model, child) => SafeArea(
//         child: Scaffold(
//           body: DecoratedBox(
//             decoration: const BoxDecoration(
//               image: DecorationImage(
//                 image: AssetImage("assets/images/loginbg.png"),
//                 fit: BoxFit.cover,
//               ),
//             ),
//             child: Padding(
//               padding: EdgeInsets.symmetric(horizontal: 40.h),
//               child: Column(
//                 mainAxisAlignment: MainAxisAlignment.spaceAround,
//                 children: [
//                   // Align(
//                   //   alignment: Alignment.bottomCenter,
//                   //   child: Padding(
//                   //     padding: EdgeInsets.only(bottom: 140.h),
//                   //     child: InkWell(
//                   //       onTap: () {
//                   //         Navigator.pushReplacement(
//                   //             context, SizeTransition1(const HomeView()));
//                   //       },
//                   //       child: const signinContainer(
//                   //         logo: 'assets/images/google.png',
//                   //         text: "Sign in with google",
//                   //       ),
//                   //     ),
//                   //   ),
//                   // ),
//                   // Align(
//                   //   alignment: Alignment.bottomCenter,
//                   //   child: Padding(
//                   //     padding: EdgeInsets.only(bottom: 90.h),
//                   //     child: InkWell(
//                   //       onTap: () {},
//                   //       child: const signinContainer(
//                   //         logo: 'assets/images/apple.png',
//                   //         text: 'Sign in with apple',
//                   //       ),
//                   //     ),
//                   //   ),
//                   // ),
//                   Padding(
//                     padding: const EdgeInsets.only(top: 80.0),
//                     child: Column(
//                       children: [
//                         TextField(
//                           controller: model.usernameController,
//                           decoration: InputDecoration(
//                             border: OutlineInputBorder(),
//                             labelText: 'Username',
//                           ),
//                         ),
//                         SizedBox(height: 10),
//                         TextField(
//                           controller: model.passwordController,
//                           decoration: InputDecoration(
//                             border: OutlineInputBorder(),
//                             labelText: 'Password',
//                           ),
//                           obscureText: true,
//                         ),
//                         SizedBox(height: 20),
//                         _loading
//                             ? CircularProgressIndicator()
//                             : SizedBox(
//                                 width: double.infinity,
//                                 height: 40.h,
//                                 child: ElevatedButton(
//                                   style: ElevatedButton.styleFrom(
//                                     backgroundColor: AppGreen,
//                                     foregroundColor: Colors.white,
//                                     shape: RoundedRectangleBorder(
//                                       borderRadius: BorderRadius.circular(
//                                         3,
//                                       ), // No rounded corners
//                                     ),
//                                     // Text (and icon) color
//                                     // Sets the background color to blue
//                                   ),

//                                   onPressed: () async {
//                                     // await EasyLoading.show(
//                                     //   status: 'Authenticating...',
//                                     //   maskType: EasyLoadingMaskType.black,
//                                     // );
//                                     Navigator.pushReplacement(
//                                       // ignore: use_build_context_synchronously
//                                       context,
//                                       SizeTransition1(const HomeView(pageId: 1,)),
//                                     );
//                                     model.onLoginPressed(context);
//                                   },
//                                   child: Text('Login'),
//                                 ),
//                               ),
                    
//                       ],
//                     ),
//                   ),

//                   // Align(
//                   //   alignment: Alignment.bottomCenter,
//                   //   child: Padding(
//                   //     padding: EdgeInsets.only(bottom: 40.0),
//                   //     child: Row(
//                   //       mainAxisAlignment: MainAxisAlignment.center,
//                   //       children: [
//                   //         Text('Select Country',
//                   //             style: TextStyle(color: Colors.white)),
//                   //         SizedBox(width: 13.w),
//                   //         DropdownButton(
//                   //           // Initial Value
//                   //           value: dropdownvalue,
//                   //           // borderRadius: BorderRadius.circular(30),
//                   //           underline: Container(),
//                   //           // Down Arrow Icon
//                   //           icon: const Icon(
//                   //             Icons.keyboard_arrow_down,
//                   //             color: Colors.white,
//                   //             size: 15,
//                   //           ),
//                   //           dropdownColor: const Color.fromARGB(255, 26, 145, 76),

//                   //           // Array list of items
//                   //           items: items.map((String items) {
//                   //             return DropdownMenuItem(
//                   //                 value: items,
//                   //                 child: Padding(
//                   //                   padding:
//                   //                       const EdgeInsets.symmetric(vertical: 0.0),
//                   //                   child: Text(
//                   //                     items,
//                   //                     style: TextStyle(
//                   //                         color: Colors.white, fontSize: 12.sp),
//                   //                   ),
//                   //                 ));
//                   //           }).toList(),
//                   //           // After selecting the desired option,it will
//                   //           // change button value to selected value
//                   //           onChanged: (String? newValue) {
//                   //             setState(() {
//                   //               dropdownvalue = newValue!;
//                   //             });
//                   //           },
//                   //         ),
//                   //       ],
//                   //     ),
//                   //   ),
//                   // )
//                 ],
//               ),
//             ),
//           ),
//         ),
//       ),
//     );
//   }
// }

// class signinContainer extends StatelessWidget {
//   final dynamic text;
//   final dynamic logo;

//   // ignore: avoid_types_as_parameter_names
//   const signinContainer({super.key, Key, required this.text, this.logo});

//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       decoration: BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.circular(30),
//       ),
//       //padding: const EdgeInsets.all(14),

//       ///
//       width: double.infinity,
//       height: 40,
//       child: Row(
//         mainAxisAlignment: MainAxisAlignment.center,
//         children: [
//           Image.asset(
//             logo,
//             height: 25,
//             width: 25,
//             fit: BoxFit.cover,
//             // filterQuality: FilterQuality.high,
//           ),
//           SizedBox(width: 5.h),
//           Text(
//             text,
//             style: TextStyle(fontWeight: FontWeight.bold, color: AppGreen),
//           ),
//         ],
//       ),
//     );
//   }
// }
