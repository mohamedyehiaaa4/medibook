
class DoctorsScreen extends StatefulWidget {
  const DoctorsScreen({super.key});

  @override
  State<DoctorsScreen> createState() => _DoctorsScreenState();
}

class _DoctorsScreenState extends State<DoctorsScreen> {
    List<Doctor> _doctors = [];
    String? _error;
    bool _loading = false;

    @override
    void initState() {

    super.initState();
    
    _loadDoctors();
            }

    Future<void> _loadDoctors() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final api = ServiceScope.of(context).api;
      final doctors = await api.fetchDoctors();

      if (!mounted) return;

      setState(() {
        _doctors = doctors;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _error = e.toString();
        _loading = false;
      });
    }
  }
 
}
