import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

typedef SelectedTimeCallBack = void Function(TimeOfDay? value);

class ButtonTimePicker extends StatefulWidget {
  const ButtonTimePicker({super.key, this.taskTime,this.selectedTimeCallBack});

  final TimeOfDay? taskTime;
  final SelectedTimeCallBack? selectedTimeCallBack;

  @override
  State<ButtonTimePicker> createState() => _ButtonTimePickerState();
}

class _ButtonTimePickerState extends State<ButtonTimePicker> {
  TimeOfDay? _selectedTime;

  @override
  Widget build(BuildContext context) {
    _selectedTime = _selectedTime??widget.taskTime;
    
    return ElevatedButton(
      child: Text('${_selectedTime==null?AppLocalizations.of(context)!.datePickerButtonPlaceholder:_selectedTime?.format(context)}'),
      onPressed: () async {
        final TimeOfDay? time = await showTimePicker(
          context: context,
          initialTime: TimeOfDay.now(),
          builder: (BuildContext context, Widget? child) {
            // We just wrap these environmental changes around the
            // child in this builder so that we can apply the
            // options selected above. In regular usage, this is
            // rarely necessary, because the default values are
            // usually used as-is.
            return Theme(
              data: Theme.of(context).copyWith(
                materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              child: Directionality(
                textDirection: TextDirection.ltr,
                child: MediaQuery(
                  data: MediaQuery.of(context).copyWith(
                    alwaysUse24HourFormat: true,
                  ),
                  child: child!,
                ),
              ),
            );
          },
        );

        setState(() {
          _selectedTime = time;
        });
        widget.selectedTimeCallBack!(_selectedTime);
      },
    );
  }
}
