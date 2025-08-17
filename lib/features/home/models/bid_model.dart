import 'bidder_model.dart';

class BidModel {
  int? bidderNumber;
  List<BidderModel>? bidders;

  BidModel({
    this.bidderNumber,
    this.bidders,
  });

  BidModel.fromJson(Map<String, dynamic> json) {
    try {
      bidderNumber = json['bidderNumber'];

      if (json['bidders'] != null) {
        bidders = <BidderModel>[];
        json['bidders'].forEach((v) {
          print("vvvvvvvvvv $v");
          bidders!.add(BidderModel.fromJson(v));
        });
        print("biddersbidders $bidders");
      } else {
        bidders = [];
      }
    } catch (e) {
      print("eeeeeeee $e");
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['bidderNumber'] = bidderNumber;

    if (bidders != null) {
      data['bidders'] = bidders!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}
