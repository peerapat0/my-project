import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/services.dart';


class AdminJobsPage extends StatefulWidget {
  @override
  _AdminJobsPageState createState() => _AdminJobsPageState();
}

class _AdminJobsPageState extends State<AdminJobsPage> {
  String _searchText = '';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
      title: Text('รายการที่อยู่งาน'),
      automaticallyImplyLeading: false, 
    ),
      body: Column(
        children: [
          // ช่องค้นหา
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: TextField(
              decoration: InputDecoration(
                hintText: 'ค้นหาชื่อวัดหรือรหัสงาน...',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
              ),
              onChanged: (value) {
                setState(() {
                  _searchText = value.toLowerCase();
                });
              },
            ),
          ),
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('addresses')
                  .limit(10) // ✅ โชว์แค่ 10 งาน
                  .snapshots(),
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return Center(child: Text('เกิดข้อผิดพลาด: ${snapshot.error}'));
                }
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return Center(child: CircularProgressIndicator());
                }

                final docs = snapshot.data!.docs;

                // กรองจากข้อความค้นหา
                final filteredDocs = docs.where((doc) {
                  final data = doc.data()! as Map<String, dynamic>;
                  final name = data['name']?.toString().toLowerCase() ?? '';
                  final jobcode = data['job_code']?.toString().toLowerCase() ?? '';
                  return name.contains(_searchText) || jobcode.contains(_searchText);
                }).toList();

                if (filteredDocs.isEmpty) {
                  return Center(child: Text('ไม่พบข้อมูลที่ค้นหา'));
                }

                return ListView.builder(
                  itemCount: filteredDocs.length,
                  itemBuilder: (context, index) {
                    final data = filteredDocs[index].data()! as Map<String, dynamic>;

                    return Card(
                      margin: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      child: ListTile(
                        title: Text(data['name'] ?? 'ไม่ระบุชื่อ'),
                        subtitle: Text(
                          'รหัสงาน: ${data['job_code'] ?? '-'}\n'
                          'สถานที่: ${data['location'] ?? '-'}\n'
                          'วันที่: ${data['date'] ?? '-'}',
                        ),
                        isThreeLine: true,
                        trailing: Icon(Icons.arrow_forward_ios),
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => JobDetailPage(jobData: data),
                            ),
                          );
                        },
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}



class JobDetailPage extends StatelessWidget {
  final Map<String, dynamic> jobData;

  const JobDetailPage({required this.jobData});

  @override
  Widget build(BuildContext context) {
    List ceremonySchedule = jobData['ceremony_schedule'] ?? [];
    List ceremonyActivity = jobData['ceremony_activity'] ?? [];

    return Scaffold(
      appBar: AppBar(
        title: Text('รายละเอียดงานศพ'),
      ),
      body: Padding(
        padding: EdgeInsets.all(16),
        child: ListView(
          children: [
            Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          'รหัสงาน: ${jobData['job_code'] ?? '-'}',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.copy, size: 20),
                        tooltip: 'คัดลอกรหัสงาน',
                        onPressed: () {
                          final jobId = jobData['job_code']?.toString() ?? '';
                          if (jobId.isNotEmpty) {
                            Clipboard.setData(ClipboardData(text: jobId));
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('คัดลอกรหัสงานแล้ว')),
                            );
                          }
                        },
                      ),
                    ],
                  ),

            SizedBox(height: 8),
            Text('ชื่อ: ${jobData['name'] ?? '-'}'),
            Text('สถานที่: ${jobData['location'] ?? '-'}'),
            Text('ชื่อผู้วายชนม์: ${jobData['deceased_name'] ?? '-'}'),
            Text('อายุ: ${jobData['deceased_age'] ?? '-'}'),
            Text('วันที่: ${jobData['date'] ?? '-'}'),
            Text('ผู้จัดงาน: ${jobData['hosts'] ?? '-'}'),
            Text('ชุดที่ใส่: ${jobData['dress_code'] ?? '-'}'),
            Text('ติดต่อ: ${jobData['contact'] ?? '-'}'),
            Text('ศาลา: ${jobData['wat_name'] ?? '-'}'),
            SizedBox(height: 16),

            Text('กำหนดการพิธี:', style: TextStyle(fontWeight: FontWeight.bold)),
            ...ceremonySchedule.map((item) => Text('- $item')).toList(),
            SizedBox(height: 16),

            Text('กิจกรรมในพิธี:', style: TextStyle(fontWeight: FontWeight.bold)),
            ...ceremonyActivity.map((item) => Text('- $item')).toList(),
            SizedBox(height: 16),

            Text('Google Maps:', style: TextStyle(fontWeight: FontWeight.bold)),
            InkWell(
              onTap: () async {
                final url = jobData['google_maps_url'];
                if (url != null) {
               
                }
              },
              child: Text(
                jobData['google_maps_url'] ?? '-',
                style: TextStyle(color: Colors.blue, decoration: TextDecoration.underline),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
