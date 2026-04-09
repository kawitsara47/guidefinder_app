import 'package:flutter/material.dart';

class PopupReview extends StatefulWidget {
  const PopupReview({super.key});

  @override
  State<PopupReview> createState() => _PopupReviewState();
}

class _PopupReviewState extends State<PopupReview> {
  int _attractionRating = 0;
  int _guideRating = 0;

  @override
  Widget build(BuildContext context) {
    // ใช้ Material เพื่อให้ UI แสดงผลได้ถูกต้องภายใน Dialog
    return Material(
      color: Colors.transparent,
      child: Center(
        child: Container(
          width: MediaQuery.of(context).size.width * 0.85,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 40),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // วงกลมชั้นเดียวตามที่แก้ไข
              Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: const Color(0xFFE94560), width: 4),
                ),
                child: const Icon(
                  Icons.question_mark,
                  size: 50,
                  color: Color(0xFFE94560),
                ),
              ),
              const SizedBox(height: 24),

              const Text(
                'รีวิวสถานที่ท่องเที่ยว',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const Text(
                'ทริปนี้ถูกใจแค่ไหน?',
                style: TextStyle(color: Colors.grey, fontSize: 14),
              ),
              const SizedBox(height: 12),
              _buildStarRating(
                rating: _attractionRating,
                onRatingChanged: (val) => setState(() => _attractionRating = val),
              ),

              const SizedBox(height: 32),

              const Text(
                'รีวิวไกด์',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const Text(
                'ไกด์ดูแลเป็นอย่างไรบ้าง?',
                style: TextStyle(color: Colors.grey, fontSize: 14),
              ),
              const SizedBox(height: 12),
              _buildStarRating(
                rating: _guideRating,
                onRatingChanged: (val) => setState(() => _guideRating = val),
              ),

              const SizedBox(height: 40),

              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(context),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: const Color(0xFFE94560),
                        side: const BorderSide(color: Color(0xFFE94560)),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                      child: const Text('Cancel'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () => Navigator.pop(context),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF3F51B5),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        elevation: 0,
                      ),
                      child: const Text('Submit'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStarRating({required int rating, required Function(int) onRatingChanged}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(5, (index) {
        return GestureDetector(
          onTap: () => onRatingChanged(index + 1),
          child: Icon(
            index < rating ? Icons.star : Icons.star_border,
            color: const Color(0xFFFFD700),
            size: 40,
          ),
        );
      }),
    );
  }
}