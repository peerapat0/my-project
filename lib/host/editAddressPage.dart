import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class EditAddressPage extends StatefulWidget {
  final DocumentSnapshot? editAddress;

  EditAddressPage({this.editAddress});

  @override
  _EditAddressPageState createState() => _EditAddressPageState();
}

class _EditAddressPageState extends State<EditAddressPage> {
  final _formKey = GlobalKey<FormState>();
  TextEditingController _nameController = TextEditingController();
  TextEditingController _locationController = TextEditingController();
  TextEditingController _deceasedNameController = TextEditingController();
  TextEditingController _deceasedAgeController = TextEditingController();
  List<TextEditingController> _ceremonyScheduleControllers = [];
  List<TextEditingController> _ceremonyActivityControllers = [];
  TextEditingController _hostsController = TextEditingController();
  TextEditingController _dressCodeController = TextEditingController();
  TextEditingController _contactController = TextEditingController();
  TextEditingController _dateController = TextEditingController();
 TextEditingController _watNameController = TextEditingController();
  @override
  void initState() {
    super.initState();
    if (widget.editAddress != null) {
      var data = widget.editAddress!.data() as Map<String, dynamic>;

      _nameController.text = data['name'] ?? '';
      _locationController.text = data['location'] ?? '';
      _deceasedNameController.text = data['deceased_name'] ?? '';
      _deceasedAgeController.text = data['deceased_age'] ?? '';
      _hostsController.text = data['hosts'] ?? '';
      _dressCodeController.text = data['dress_code'] ?? '';
      _contactController.text = data['contact'] ?? '';
      _dateController.text = data['date'] ?? '';
      _watNameController.text = data['wat_name'] ?? '';

      // Handle ceremony_schedule which may be a list
      var ceremonySchedule = data['ceremony_schedule'];
      if (ceremonySchedule != null && ceremonySchedule is List) {
        for (var schedule in ceremonySchedule) {
          _ceremonyScheduleControllers.add(TextEditingController(text: schedule));
        }
      }

      // Handle ceremony_activity which may be a list
      var ceremonyActivity = data['ceremony_activity'];
      if (ceremonyActivity != null && ceremonyActivity is List) {
        for (var activity in ceremonyActivity) {
          _ceremonyActivityControllers.add(TextEditingController(text: activity));
        }
      }
    }
  }

  Widget buildSection({
  required String label,
  required String hint,
  required TextEditingController controller,
  TextInputType inputType = TextInputType.text,
  bool isNumber = false,
  bool isDate = false, // Added flag for date
}) {
  if (isDate) {
    // For date field, use GestureDetector + AbsorbPointer to block keyboard but allow tap for DatePicker
    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
      child: GestureDetector(
        onTap: () async {
          DateTime? selectedDate = await showDatePicker(
            context: context,
            initialDate: DateTime.now(),
            firstDate: DateTime(2000),
            lastDate: DateTime(2101),
          );

          if (selectedDate != null) {
            String formattedDate = "${selectedDate.day}/${selectedDate.month}/${selectedDate.year}";
            controller.text = formattedDate;
          }
        },
        child: AbsorbPointer(
          child: TextFormField(
            controller: controller,
            decoration: InputDecoration(
              labelText: label,
              hintText: hint,
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(15),
                borderSide: BorderSide(color: Colors.blueAccent, width: 1.5),
              ),
              contentPadding: EdgeInsets.symmetric(vertical: 18, horizontal: 15),
            ),
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'กรุณากรอก $label';
              }
              return null;
            },
          ),
        ),
      ),
    );
  } else {
    // For normal fields, just show normal TextFormField (no AbsorbPointer)
    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
      child: TextFormField(
        controller: controller,
        keyboardType: isNumber ? TextInputType.number : inputType,
        decoration: InputDecoration(
          labelText: label,
          hintText: hint,
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(15),
            borderSide: BorderSide(color: Colors.blueAccent, width: 1.5),
          ),
          contentPadding: EdgeInsets.symmetric(vertical: 18, horizontal: 15),
        ),
        validator: (value) {
          if (value == null || value.isEmpty) {
            return 'กรุณากรอก $label';
          }
          return null;
        },
      ),
    );
  }
}
  Widget buildCeremonyScheduleField(int index) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
      child: TextFormField(
        controller: _ceremonyScheduleControllers[index],
        decoration: InputDecoration(
          labelText: 'กำหนดการ ${index + 1}',
          hintText: 'กรุณากรอกกำหนดการ',
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(15),
            borderSide: BorderSide(color: Colors.blueAccent, width: 1.5),
          ),
          contentPadding: EdgeInsets.symmetric(vertical: 18, horizontal: 15),
        ),
        validator: (value) {
          if (value == null || value.isEmpty) {
            return 'กรุณากรอกกำหนดการที่ ${index + 1}';
          }
          return null;
        },
      ),
    );
  }

  Widget buildCeremonyActivityField(int index) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
      child: TextFormField(
        controller: _ceremonyActivityControllers[index],
        decoration: InputDecoration(
          labelText: 'กิจกรรม ${index + 1}',
          hintText: 'กรุณากรอกกิจกรรม',
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(15),
            borderSide: BorderSide(color: Colors.blueAccent, width: 1.5),
          ),
          contentPadding: EdgeInsets.symmetric(vertical: 18, horizontal: 15),
        ),
        validator: (value) {
          if (value == null || value.isEmpty) {
            return 'กรุณากรอกกิจกรรมที่ ${index + 1}';
          }
          return null;
        },
      ),
    );
  }

  void _saveAddress() {
  if (_formKey.currentState!.validate()) {
    Map<String, dynamic> addressData = {
      'name': _nameController.text.isEmpty ? '-' : _nameController.text,
      'location': _locationController.text.isEmpty ? '-' : _locationController.text,
      'deceased_name': _deceasedNameController.text.isEmpty ? '-' : _deceasedNameController.text,
      'deceased_age': _deceasedAgeController.text.isEmpty ? '-' : _deceasedAgeController.text,
      'ceremony_schedule': _ceremonyScheduleControllers.map((e) => e.text.isEmpty ? '-' : e.text).toList(),
      'ceremony_activity': _ceremonyActivityControllers.map((e) => e.text.isEmpty ? '-' : e.text).toList(),
      'hosts': _hostsController.text.isEmpty ? '-' : _hostsController.text,
      'dress_code': _dressCodeController.text.isEmpty ? '-' : _dressCodeController.text,
      'contact': _contactController.text.isEmpty ? '-' : _contactController.text,
      'date': _dateController.text.isEmpty ? '-' : _dateController.text,
      'wat_name': _watNameController.text.isEmpty ? '-' : _watNameController.text,
    };

    if (widget.editAddress == null) {
      FirebaseFirestore.instance.collection('addresses').add(addressData);
    } else {
      FirebaseFirestore.instance
          .collection('addresses')
          .doc(widget.editAddress!.id)
          .update(addressData);
    }

    Navigator.pop(context);
  }
}


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.editAddress == null ? 'เพิ่มที่อยู่งาน' : 'แก้ไขที่อยู่งาน'),
        backgroundColor: const Color.fromARGB(255, 0, 0, 0),
        foregroundColor:  const Color.fromARGB(255, 255, 255, 255),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(20.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              buildSection(
                label: 'ชื่อที่อยู่งาน',
                hint: 'กรุณากรอกชื่อที่อยู่งาน',
                controller: _nameController,
              ),
              buildSection(
                label: 'สถานที่',
                hint: 'กรุณากรอกสถานที่',
                controller: _locationController,
              ),
              buildSection(
                label: 'ชื่อผู้วายชนม์',
                hint: 'กรุณากรอกชื่อผู้วายชนม์',
                controller: _deceasedNameController,
              ),
              buildSection(
                label: 'อายุผู้วายชนม์',
                hint: 'กรุณากรอกอายุผู้วายชนม์',
                controller: _deceasedAgeController,
                isNumber: true,
              ),
              // Display all ceremony schedules
              ...List.generate(_ceremonyScheduleControllers.length, (index) {
                return buildCeremonyScheduleField(index);
              }),
              ElevatedButton(
                onPressed: () {
                  setState(() {
                    _ceremonyScheduleControllers.add(TextEditingController());
                  });
                },
                child: Text('เพิ่มกำหนดการ'),
              ),
              SizedBox(height: 15),
              // Display all ceremony activities
              ...List.generate(_ceremonyActivityControllers.length, (index) {
                return buildCeremonyActivityField(index);
              }),
              ElevatedButton(
                onPressed: () {
                  setState(() {
                    _ceremonyActivityControllers.add(TextEditingController());
                  });
                },
                child: Text('เพิ่มกิจกรรม'),
              ),
              SizedBox(height: 15),
              buildSection(
                label: 'เจ้าภาพ',
                hint: 'กรุณากรอกชื่อเจ้าภาพ',
                controller: _hostsController,
              ),
                buildSection(
                label: 'ศาลาวัด',
                hint: 'กรุณากรอกศาลาวัด',
                controller: _watNameController,
              ),

              buildSection(
                label: 'การแต่งกาย',
                hint: 'กรุณากรอกการแต่งกาย',
                controller: _dressCodeController,
              ),
              buildSection(
                label: 'ติดต่อ',
                hint: 'กรุณากรอกข้อมูลติดต่อ',
                controller: _contactController,
              ),
              buildSection(
                label: 'วันที่',
                hint: 'กรุณากรอกวันที่',
                controller: _dateController,
                inputType: TextInputType.datetime,
                isDate: true, // Enable date selection
              ),
            
              SizedBox(height: 30),
              Center(
                child: ElevatedButton(
                  onPressed: _saveAddress,
                  child: Text(widget.editAddress == null ? 'บันทึก' : 'อัพเดท'),
                  style: ElevatedButton.styleFrom(
                    padding: EdgeInsets.symmetric(vertical: 14, horizontal: 35),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                    backgroundColor: const Color.fromARGB(255, 0, 0, 0),
                    foregroundColor: const Color.fromARGB(255, 255, 255, 255),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
