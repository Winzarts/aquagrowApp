import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/schedule.dart';
import '../providers/garden_provider.dart';

class SchedulePage extends StatelessWidget {
  const SchedulePage({super.key});

  @override
  Widget build(BuildContext context) {
    final garden = context.watch<GardenProvider>();
    final schedules = garden.schedules;
    final primaryColor = Theme.of(context).colorScheme.primary;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Jadwal Penyiraman'),
        backgroundColor: Colors.transparent,
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(20),
        itemCount: schedules.length,
        itemBuilder: (context, index) {
          final schedule = schedules[index];
          return Card(
            margin: const EdgeInsets.only(bottom: 16),
            child: ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              title: Text(
                schedule.name,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              subtitle: Text(
                '${schedule.timeString} • Durasi: ${schedule.durationSeconds}s',
                style: const TextStyle(fontSize: 16),
              ),
              trailing: Switch(
                value: schedule.isActive,
                onChanged: (val) {
                  garden.updateSchedule(IrrigationSchedule(
                    id: schedule.id,
                    name: schedule.name,
                    hour: schedule.hour,
                    minute: schedule.minute,
                    isActive: val,
                    durationSeconds: schedule.durationSeconds,
                  ));
                },
              ),
              onLongPress: () {
                _showDeleteDialog(context, garden, schedule.id);
              },
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddScheduleDialog(context, garden),
        label: const Text('Tambah Jadwal'),
        icon: const Icon(Icons.add),
        backgroundColor: primaryColor,
        foregroundColor: Colors.white,
      ),
    );
  }

  void _showDeleteDialog(BuildContext context, GardenProvider garden, String id) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus Jadwal?'),
        content: const Text('Apakah Anda yakin ingin menghapus jadwal ini?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Batal')),
          TextButton(
            onPressed: () {
              garden.deleteSchedule(id);
              Navigator.pop(context);
            },
            child: const Text('Hapus', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  void _showAddScheduleDialog(BuildContext context, GardenProvider garden) {
    TimeOfDay selectedTime = TimeOfDay.now();
    final nameController = TextEditingController(text: 'Jadwal Baru');
    final durationController = TextEditingController(text: '30');

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
          left: 24,
          right: 24,
          top: 24,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Tambah Jadwal Penyiraman',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),
            TextField(
              controller: nameController,
              decoration: const InputDecoration(labelText: 'Nama Jadwal'),
            ),
            const SizedBox(height: 16),
            ListTile(
              title: const Text('Waktu'),
              trailing: Text(
                '${selectedTime.hour}:${selectedTime.minute}',
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
              ),
              onTap: () async {
                final time = await showTimePicker(
                  context: context,
                  initialTime: selectedTime,
                );
                if (time != null) {
                  selectedTime = time;
                }
              },
            ),
            const SizedBox(height: 16),
            TextField(
              controller: durationController,
              decoration: const InputDecoration(
                labelText: 'Durasi (detik)',
                suffixText: 's',
              ),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 32),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Theme.of(context).colorScheme.primary,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.all(16),
                ),
                onPressed: () {
                  garden.addSchedule(IrrigationSchedule(
                    id: '',
                    name: nameController.text,
                    hour: selectedTime.hour,
                    minute: selectedTime.minute,
                    durationSeconds: int.tryParse(durationController.text) ?? 30,
                  ));
                  Navigator.pop(context);
                },
                child: const Text('Simpan Jadwal'),
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}
