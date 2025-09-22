import 'package:flutter/material.dart';
import 'package:rxdart/rxdart.dart';

class DebounceSearchBox extends StatefulWidget {
  final Function(String) onSearch;
  final FocusNode? focusNode;
   final String? hintText;

  const DebounceSearchBox({Key? key, required this.onSearch, this.focusNode, this.hintText})
      : super(key: key);

  @override
  State<DebounceSearchBox> createState() => _DebounceSearchBoxState();
}

class _DebounceSearchBoxState extends State<DebounceSearchBox> {
  final TextEditingController _searchController = TextEditingController();
  final _searchSubject = BehaviorSubject<String>();

  @override
  void initState() {
    _searchSubject
        .debounceTime(const Duration(milliseconds: 500))
        .listen((searchQuery) {
      widget.onSearch(searchQuery);
    });
    super.initState();
  }

  @override
  void dispose() {
    _searchSubject.close();
    _searchController.dispose();
    super.dispose();
  }

  void clear() {
    _searchController.clear();
    widget.onSearch("");
    FocusScope.of(context).unfocus();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 48,
      margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
      alignment: Alignment.centerLeft,
      padding: const EdgeInsets.symmetric(horizontal: 8),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        color: const Color(0xffF2F4F5),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          const Icon(
            Icons.search,
            size: 20,
            color: Colors.black,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: TextField(
              controller: _searchController,
              onChanged: (value) => _searchSubject.add(value),
              focusNode: widget.focusNode,
              style: const TextStyle(
                fontWeight: FontWeight.normal,
                fontSize: 16,
                height: 1.36,
                color: Color(0xff75778F),
              ),
              textAlignVertical: TextAlignVertical.center,
              keyboardType: TextInputType.text,
              decoration: InputDecoration(
                border: InputBorder.none,
                isDense: true,
                contentPadding: EdgeInsets.zero,
                hintText: widget.hintText ?? "Search...",
                suffixIcon: widget.focusNode?.hasFocus == true
                    ? GestureDetector(
                  onTap: () => clear(),
                  child: const Icon(
                    Icons.clear,
                    color: Color(0xff4F4F4F),
                    size: 20,
                  ),
                )
                    : null,
              ),
            ),
          ),
        ],
      ),
    );

  }
}
