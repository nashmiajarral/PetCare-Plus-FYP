import 'package:flutter/material.dart';

class DoctorWaitingPage
    extends StatelessWidget {

  const DoctorWaitingPage({
    super.key,
  });

  @override
  Widget build(BuildContext context) {

    return Scaffold(

      appBar: AppBar(
        title: const Text(
          "Doctor Approval",
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
      ),

      body: Center(
        child: Padding(
          padding:
          const EdgeInsets.all(24),

          child: Column(
            mainAxisAlignment:
            MainAxisAlignment.center,

            children: [

              const Icon(
                Icons.hourglass_top,
                size: 100,
                color: Colors.orange,
              ),

              const SizedBox(height: 20),

              const Text(
                "Application Under Review",

                style: TextStyle(
                  fontSize: 24,
                  fontWeight:
                  FontWeight.bold,
                ),
              ),

              const SizedBox(height: 12),

              const Text(
                "Your doctor application is waiting for admin approval.",

                textAlign:
                TextAlign.center,

                style: TextStyle(
                  fontSize: 16,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
