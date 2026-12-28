import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'database_helper.dart';
import 'notification_service.dart';

final db = DatabaseHelper.instance;
final money = NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);
final dateFormat = DateFormat('dd MMM yyyy', 'id_ID');

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('id_ID', null);
  await NotificationService.instance.init();
  runApp(const TaniApp());
}

class TaniApp extends StatelessWidget {
  const TaniApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Tani Cerdas', debugShowCheckedModeBanner: false,
    theme: ThemeData(colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF287A45)), useMaterial3: true, scaffoldBackgroundColor: const Color(0xFFF5F8F3)),
    home: const HomePage(),
  );
}

class HomePage extends StatefulWidget { const HomePage({super.key}); @override State<HomePage> createState() => _HomePageState(); }
class _HomePageState extends State<HomePage> {
  int tab = 0;
  final pages = const [DashboardPage(), PlantsPage(), SchedulePage(), HarvestPage(), PricesPage()];
  @override Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('🌱 Tani Cerdas', style: TextStyle(fontWeight: FontWeight.bold)), backgroundColor: Colors.white),
    body: pages[tab],
    bottomNavigationBar: NavigationBar(selectedIndex: tab, onDestinationSelected: (v) => setState(() => tab = v), destinations: const [
      NavigationDestination(icon: Icon(Icons.dashboard_outlined), selectedIcon: Icon(Icons.dashboard), label: 'Beranda'),
      NavigationDestination(icon: Icon(Icons.grass_outlined), selectedIcon: Icon(Icons.grass), label: 'Tanaman'),
      NavigationDestination(icon: Icon(Icons.notifications_active_outlined), selectedIcon: Icon(Icons.notifications_active), label: 'Jadwal'),
      NavigationDestination(icon: Icon(Icons.agriculture_outlined), selectedIcon: Icon(Icons.agriculture), label: 'Panen'),
      NavigationDestination(icon: Icon(Icons.storefront_outlined), selectedIcon: Icon(Icons.storefront), label: 'Harga'),
    ]),
  );
}

class DashboardPage extends StatefulWidget { const DashboardPage({super.key}); @override State<DashboardPage> createState() => _DashboardPageState(); }
class _DashboardPageState extends State<DashboardPage> {
  Future<Map<String, int>> counts() async => {'Tanaman': (await db.all('plants')).length, 'Jadwal': (await db.schedules()).where((e) => e['done'] == 0).length, 'Catatan panen': (await db.all('harvests')).length};
  @override Widget build(BuildContext context) => FutureBuilder<Map<String,int>>(future: counts(), builder: (c,s) {
    final data = s.data ?? {};
    return ListView(padding: const EdgeInsets.all(16), children: [
      Container(padding: const EdgeInsets.all(20), decoration: BoxDecoration(color: const Color(0xFF287A45), borderRadius: BorderRadius.circular(20)), child: const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('Kelola lahan lebih teratur', style: TextStyle(color: Colors.white, fontSize: 21, fontWeight: FontWeight.bold)), SizedBox(height: 8), Text('Catat tanaman, rawat tepat waktu, dan pantau hasil panen dalam satu aplikasi.', style: TextStyle(color: Colors.white70))]),),
      const SizedBox(height: 18), const Text('Ringkasan kebun', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)), const SizedBox(height: 10),
      Row(children: [for (final entry in data.entries) Expanded(child: Card(child: Padding(padding: const EdgeInsets.all(13), child: Column(children: [Text('${entry.value}', style: const TextStyle(fontSize: 25, fontWeight: FontWeight.bold, color: Color(0xFF287A45))), Text(entry.key, textAlign: TextAlign.center, style: const TextStyle(fontSize: 12))]))))]),
      const SizedBox(height: 14), const Text('Mulai dari sini', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
      _actionTile(context, Icons.add_circle_outline, 'Tambah tanaman', 'Catat jenis dan tanggal tanam', 1),
      _actionTile(context, Icons.alarm_add, 'Buat pengingat', 'Atur jadwal pupuk atau penyiraman', 2),
      _actionTile(context, Icons.note_add_outlined, 'Catat hasil panen', 'Simpan jumlah dan kualitas panen', 3),
      const SizedBox(height: 12), const Text('Tips: Harga komoditas pada aplikasi dapat diperbarui manual sesuai pasar setempat.', style: TextStyle(color: Colors.black54)),
    ]);
  });
  Widget _actionTile(BuildContext c, IconData icon, String title, String sub, int index) => Card(child: ListTile(leading: Icon(icon, color: const Color(0xFF287A45)), title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)), subtitle: Text(sub), trailing: const Icon(Icons.chevron_right), onTap: () => (c.findAncestorStateOfType<_HomePageState>()?.setState(() => c.findAncestorStateOfType<_HomePageState>()!.tab = index))));
}

class PlantsPage extends StatefulWidget { const PlantsPage({super.key}); @override State<PlantsPage> createState() => _PlantsPageState(); }
class _PlantsPageState extends State<PlantsPage> {
  Future<void> addPlant() async {
    final name = TextEditingController();
    final variety = TextEditingController();
    final area = TextEditingController();
    final notes = TextEditingController();
    DateTime planted = DateTime.now();
    DateTime? harvest;

    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setD) => AlertDialog(
          title: const Text('Tambah tanaman'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(controller: name, decoration: const InputDecoration(labelText: 'Jenis tanaman *', hintText: 'Contoh: Cabai')),
                TextField(controller: variety, decoration: const InputDecoration(labelText: 'Varietas (opsional)')),
                TextField(controller: area, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Luas lahan (m²)')),
                TextField(controller: notes, decoration: const InputDecoration(labelText: 'Catatan')),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Tanggal tanam'),
                  subtitle: Text(dateFormat.format(planted)),
                  trailing: const Icon(Icons.calendar_month),
                  onTap: () async {
                    final d = await showDatePicker(context: ctx, initialDate: planted, firstDate: DateTime(2000), lastDate: DateTime(2100));
                    if (d != null) setD(() => planted = d);
                  },
                ),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Perkiraan panen'),
                  subtitle: Text(harvest == null ? 'Belum ditentukan' : dateFormat.format(harvest!)),
                  trailing: const Icon(Icons.event),
                  onTap: () async {
                    final d = await showDatePicker(context: ctx, initialDate: harvest ?? planted.add(const Duration(days: 90)), firstDate: planted, lastDate: DateTime(2100));
                    if (d != null) setD(() => harvest = d);
                  },
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Batal')),
            FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Simpan')),
          ],
        ),
      ),
    );

    if (ok == true && name.text.trim().isNotEmpty) {
      await db.insert('plants', {
        'name': name.text.trim(),
        'variety': variety.text.trim(),
        'planting_date': planted.toIso8601String(),
        'harvest_date': harvest?.toIso8601String(),
        'area': double.tryParse(area.text) ?? 0,
        'notes': notes.text,
      });
      if (mounted) setState(() {});
    }
  }
  @override Widget build(BuildContext context) => Scaffold(body: FutureBuilder<List<Map<String,Object?>>>(future: db.plants(), builder: (c,s) { final rows=s.data??[]; if(s.connectionState==ConnectionState.waiting)return const Center(child:CircularProgressIndicator()); return rows.isEmpty ? const EmptyState(text:'Belum ada tanaman. Tambahkan tanaman pertama untuk mulai mencatat.') : ListView.builder(padding: const EdgeInsets.all(12), itemCount:rows.length,itemBuilder:(c,i){final p=rows[i]; return Card(child: ListTile(leading: const CircleAvatar(child: Icon(Icons.grass)), title: Text('${p['name']}',style: const TextStyle(fontWeight:FontWeight.bold)), subtitle: Text('${p['variety']??''}\nTanam: ${dateFormat.format(DateTime.parse('${p['planting_date']}'))}${p['harvest_date']==null?'':' • Panen: ${dateFormat.format(DateTime.parse('${p['harvest_date']}'))}'}'), isThreeLine:true, trailing: IconButton(icon: const Icon(Icons.delete_outline),onPressed:() async {await db.delete('plants',p['id'] as int);setState((){});})));}); }), floatingActionButton: FloatingActionButton.extended(onPressed:addPlant, icon:const Icon(Icons.add),label:const Text('Tanaman baru')));
}

class SchedulePage extends StatefulWidget { const SchedulePage({super.key}); @override State<SchedulePage> createState()=>_SchedulePageState(); }
class _SchedulePageState extends State<SchedulePage> {
  Future<void> addSchedule() async {
    final plants = await db.plants();
    if (!mounted) return;
    final title = TextEditingController();
    final notes = TextEditingController();
    int? plantId = plants.isEmpty ? null : plants.first['id'] as int;
    String kind = 'Penyiraman';
    DateTime due = DateTime.now().add(const Duration(hours: 1));

    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setD) => AlertDialog(
          title: const Text('Buat pengingat'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                DropdownButtonFormField<String>(
                  value: kind,
                  decoration: const InputDecoration(labelText: 'Jenis kegiatan'),
                  items: const [
                    DropdownMenuItem(value: 'Penyiraman', child: Text('Penyiraman')),
                    DropdownMenuItem(value: 'Pemupukan', child: Text('Pemupukan')),
                    DropdownMenuItem(value: 'Pengendalian hama', child: Text('Pengendalian hama')),
                    DropdownMenuItem(value: 'Lainnya', child: Text('Lainnya')),
                  ],
                  onChanged: (v) => setD(() => kind = v ?? kind),
                ),
                if (plants.isNotEmpty)
                  DropdownButtonFormField<int>(
                    value: plantId,
                    decoration: const InputDecoration(labelText: 'Tanaman'),
                    items: plants.map((p) => DropdownMenuItem<int>(value: p['id'] as int, child: Text('${p['name']}'))).toList(),
                    onChanged: (v) => setD(() => plantId = v),
                  ),
                TextField(controller: title, decoration: const InputDecoration(labelText: 'Judul/keterangan *', hintText: 'Contoh: Pupuk NPK')),
                TextField(controller: notes, decoration: const InputDecoration(labelText: 'Catatan')),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Waktu pengingat'),
                  subtitle: Text(DateFormat('dd MMM yyyy, HH:mm').format(due)),
                  trailing: const Icon(Icons.schedule),
                  onTap: () async {
                    final d = await showDatePicker(context: ctx, initialDate: due, firstDate: DateTime.now(), lastDate: DateTime(2100));
                    if (d == null) return;
                    final t = await showTimePicker(context: ctx, initialTime: TimeOfDay.fromDateTime(due));
                    if (t != null) setD(() => due = DateTime(d.year, d.month, d.day, t.hour, t.minute));
                  },
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Batal')),
            FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Simpan')),
          ],
        ),
      ),
    );

    if (ok == true && title.text.trim().isNotEmpty) {
      final id = DateTime.now().millisecondsSinceEpoch.remainder(2147483647);
      await db.insert('schedules', {
        'plant_id': plantId,
        'title': title.text.trim(),
        'kind': kind,
        'due_at': due.toIso8601String(),
        'notes': notes.text,
        'notification_id': id,
      });
      await NotificationService.instance.schedule(id: id, title: 'Pengingat $kind', body: title.text.trim(), date: due);
      if (mounted) setState(() {});
    }
  }
  @override Widget build(BuildContext context)=>Scaffold(body:FutureBuilder<List<Map<String,Object?>>>(future:db.schedules(),builder:(c,s){final rows=s.data??[];if(s.connectionState==ConnectionState.waiting)return const Center(child:CircularProgressIndicator());if(rows.isEmpty)return const EmptyState(text:'Belum ada jadwal. Buat pengingat penyiraman atau pemupukan.');return ListView.builder(padding:const EdgeInsets.all(12),itemCount:rows.length,itemBuilder:(c,i){final r=rows[i];final done=r['done']==1;final date=DateTime.parse('${r['due_at']}');return Card(child:ListTile(leading:CircleAvatar(child:Icon(r['kind']=='Penyiraman'?Icons.water_drop:Icons.spa)),title:Text('${r['title']}',style:TextStyle(decoration:done?TextDecoration.lineThrough:null,fontWeight:FontWeight.bold)),subtitle:Text('${r['kind']} • ${r['plant_name']??'Tanaman umum'}\n${DateFormat('dd MMM yyyy, HH:mm').format(date)}'),isThreeLine:true,trailing:PopupMenuButton<String>(onSelected:(v)async{if(v=='done'){await db.update('schedules',{'done':done?0:1},r['id'] as int);}else{final nid=r['notification_id'] as int?;if(nid!=null)await NotificationService.instance.cancel(nid);await db.delete('schedules',r['id'] as int);}setState((){});},itemBuilder:(c)=>[PopupMenuItem(value:'done',child:Text(done?'Tandai belum selesai':'Tandai selesai')),const PopupMenuItem(value:'delete',child:Text('Hapus'))])));});}),floatingActionButton:FloatingActionButton.extended(onPressed:addSchedule,icon:const Icon(Icons.alarm_add),label:const Text('Buat jadwal')));
}

class HarvestPage extends StatefulWidget { const HarvestPage({super.key}); @override State<HarvestPage> createState()=>_HarvestPageState(); }
class _HarvestPageState extends State<HarvestPage>{
  Future<void> addHarvest() async {
    final plants = await db.plants();
    if (!mounted) return;
    final qty = TextEditingController();
    final notes = TextEditingController();
    String unit = 'kg';
    int? plantId = plants.isEmpty ? null : plants.first['id'] as int;
    DateTime date = DateTime.now();

    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setD) => AlertDialog(
          title: const Text('Catat hasil panen'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (plants.isNotEmpty)
                  DropdownButtonFormField<int>(
                    value: plantId,
                    decoration: const InputDecoration(labelText: 'Tanaman'),
                    items: plants.map((p) => DropdownMenuItem<int>(value: p['id'] as int, child: Text('${p['name']}'))).toList(),
                    onChanged: (v) => setD(() => plantId = v),
                  ),
                TextField(controller: qty, keyboardType: const TextInputType.numberWithOptions(decimal: true), decoration: const InputDecoration(labelText: 'Jumlah panen *')),
                DropdownButtonFormField<String>(
                  value: unit,
                  decoration: const InputDecoration(labelText: 'Satuan'),
                  items: const [
                    DropdownMenuItem(value: 'kg', child: Text('Kilogram (kg)')),
                    DropdownMenuItem(value: 'ton', child: Text('Ton')),
                    DropdownMenuItem(value: 'ikat', child: Text('Ikat')),
                    DropdownMenuItem(value: 'buah', child: Text('Buah')),
                  ],
                  onChanged: (v) => setD(() => unit = v ?? unit),
                ),
                TextField(controller: notes, decoration: const InputDecoration(labelText: 'Catatan kualitas/lokasi')),
                ListTile(
                  title: const Text('Tanggal panen'),
                  subtitle: Text(dateFormat.format(date)),
                  trailing: const Icon(Icons.calendar_month),
                  onTap: () async {
                    final d = await showDatePicker(context: ctx, initialDate: date, firstDate: DateTime(2000), lastDate: DateTime(2100));
                    if (d != null) setD(() => date = d);
                  },
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Batal')),
            FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Simpan')),
          ],
        ),
      ),
    );

    final quantity = double.tryParse(qty.text.replaceAll(',', '.'));
    if (ok == true && quantity != null && quantity > 0) {
      await db.insert('harvests', {
        'plant_id': plantId,
        'harvest_date': date.toIso8601String(),
        'quantity': quantity,
        'unit': unit,
        'notes': notes.text,
      });
      if (mounted) setState(() {});
    }
  }
  @override Widget build(BuildContext context)=>Scaffold(body:FutureBuilder<List<Map<String,Object?>>>(future:db.harvests(),builder:(c,s){final rows=s.data??[];if(s.connectionState==ConnectionState.waiting)return const Center(child:CircularProgressIndicator());if(rows.isEmpty)return const EmptyState(text:'Belum ada catatan panen. Simpan hasil panen agar riwayat produksi terdokumentasi.');return ListView.builder(padding:const EdgeInsets.all(12),itemCount:rows.length,itemBuilder:(c,i){final r=rows[i];return Card(child:ListTile(leading:const CircleAvatar(child:Icon(Icons.agriculture)),title:Text('${r['plant_name']??'Tanaman'} • ${r['quantity']} ${r['unit']}',style:const TextStyle(fontWeight:FontWeight.bold)),subtitle:Text('${dateFormat.format(DateTime.parse('${r['harvest_date']}'))}${(r['notes']??'').toString().isEmpty?'':'\n${r['notes']}'}'),isThreeLine:(r['notes']??'').toString().isNotEmpty,trailing:IconButton(icon:const Icon(Icons.delete_outline),onPressed:()async{await db.delete('harvests',r['id'] as int);setState((){});})));});}),floatingActionButton:FloatingActionButton.extended(onPressed:addHarvest,icon:const Icon(Icons.add),label:const Text('Catat panen')));
}

class PricesPage extends StatefulWidget { const PricesPage({super.key}); @override State<PricesPage> createState()=>_PricesPageState(); }
class _PricesPageState extends State<PricesPage>{
  Future<void> editPrice([Map<String,Object?>? item])async{final name=TextEditingController(text:'${item?['name']??''}');final price=TextEditingController(text:item==null?'':'${item['price']}');final market=TextEditingController(text:'${item?['market']??''}');final unit=TextEditingController(text:'${item?['unit']??'kg'}');final ok=await showDialog<bool>(context:context,builder:(ctx)=>AlertDialog(title:Text(item==null?'Tambah komoditas':'Ubah harga'),content:SingleChildScrollView(child:Column(mainAxisSize:MainAxisSize.min,children:[TextField(controller:name,decoration:const InputDecoration(labelText:'Nama komoditas')),TextField(controller:price,keyboardType:TextInputType.number,decoration:const InputDecoration(labelText:'Harga per satuan (Rp)')),TextField(controller:unit,decoration:const InputDecoration(labelText:'Satuan',hintText:'kg')),TextField(controller:market,decoration:const InputDecoration(labelText:'Pasar/sumber harga'))])),actions:[TextButton(onPressed:()=>Navigator.pop(ctx,false),child:const Text('Batal')),FilledButton(onPressed:()=>Navigator.pop(ctx,true),child:const Text('Simpan'))]));final value=double.tryParse(price.text.replaceAll(',','.'));if(ok==true&&name.text.trim().isNotEmpty&&value!=null&&value>=0){final data={'name':name.text.trim(),'price':value,'unit':unit.text.trim().isEmpty?'kg':unit.text.trim(),'market':market.text.trim(),'updated_at':DateTime.now().toIso8601String()};if(item==null){final existing=(await db.all('commodities')).where((e)=>e['name'].toString().toLowerCase()==name.text.trim().toLowerCase());if(existing.isNotEmpty){if(mounted)ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Komoditas sudah ada. Ubah data yang tersedia.')));return;}await db.insert('commodities',data);}else{await db.update('commodities',data,item['id'] as int);}setState((){});}}
  @override Widget build(BuildContext context)=>Scaffold(body:FutureBuilder<List<Map<String,Object?>>>(future:db.all('commodities',orderBy:'name ASC'),builder:(c,s){final rows=s.data??[];if(s.connectionState==ConnectionState.waiting)return const Center(child:CircularProgressIndicator());return ListView(padding:const EdgeInsets.all(12),children:[Container(padding:const EdgeInsets.all(14),decoration:BoxDecoration(color:const Color(0xFFFFF2D8),borderRadius:BorderRadius.circular(14)),child:const Row(crossAxisAlignment:CrossAxisAlignment.start,children:[Icon(Icons.info_outline,color:Colors.orange),SizedBox(width:10),Expanded(child:Text('Harga di bawah adalah data contoh/manual, bukan pembaruan pasar real-time. Sesuaikan dengan harga di pasar daerah Anda.'))])),const SizedBox(height:10),...rows.map((r)=>Card(child:ListTile(leading:const CircleAvatar(child:Icon(Icons.sell_outlined)),title:Text('${r['name']}',style:const TextStyle(fontWeight:FontWeight.bold)),subtitle:Text('${r['market']??'Sumber tidak dicantumkan'} • Diperbarui ${DateFormat('dd/MM/yy').format(DateTime.parse('${r['updated_at']}'))}'),trailing:Column(mainAxisAlignment:MainAxisAlignment.center,crossAxisAlignment:CrossAxisAlignment.end,children:[Text(money.format(r['price']),style:const TextStyle(fontWeight:FontWeight.bold,color:Color(0xFF287A45))),Text('per ${r['unit']}',style:const TextStyle(fontSize:11))]),onTap:()=>editPrice(r)))),const SizedBox(height:70)]);}),floatingActionButton:FloatingActionButton.extended(onPressed:()=>editPrice(),icon:const Icon(Icons.add),label:const Text('Komoditas')));
}

class EmptyState extends StatelessWidget{final String text;const EmptyState({super.key,required this.text});@override Widget build(BuildContext context)=>Center(child:Padding(padding:const EdgeInsets.all(30),child:Column(mainAxisSize:MainAxisSize.min,children:[Icon(Icons.eco_outlined,size:58,color:Colors.green.shade300),const SizedBox(height:12),Text(text,textAlign:TextAlign.center,style:const TextStyle(color:Colors.black54))])));}
