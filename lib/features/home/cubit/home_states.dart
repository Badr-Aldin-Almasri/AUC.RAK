import '../models/mazads_model.dart';

abstract class HomeStates {}

class HomeInitialState extends HomeStates {}

class GetMainCategoriesLoadingState extends HomeStates {}

class GetMainCategoriesLoadedState extends HomeStates {
  // final List<SliderModel> sliders;

  // GetSlidersLoadedState(this.sliders);
}

class GetMainCategoriesErrorState extends HomeStates {
  final String error;

  GetMainCategoriesErrorState(this.error);
}

class GetMainSlidersLoadingState extends HomeStates {}

class GetMainSlidersLoadedState extends HomeStates {
  // final List<SliderModel> sliders;

  // GetSlidersLoadedState(this.sliders);
}

class GetMainSlidersErrorState extends HomeStates {
  final String error;

  GetMainSlidersErrorState(this.error);
}

class GetCodeLoadingState extends HomeStates {}

class GetCodeLoadedState extends HomeStates {
  // final List<SliderModel> sliders;

  // GetSlidersLoadedState(this.sliders);
}

class GetCodeErrorState extends HomeStates {
  final String error;

  GetCodeErrorState(this.error);
}

class GenerateCodeForAuctionLoadingState extends HomeStates {}

class GenerateCodeForAuctionLoadedState extends HomeStates {
  // final List<SliderModel> sliders;

  // GetSlidersLoadedState(this.sliders);
}

class GenerateCodeForAuctionErrorState extends HomeStates {
  final String error;

  GenerateCodeForAuctionErrorState(this.error);
}

class CheckAuctionCodeLoadingState extends HomeStates {}

class CheckAuctionCodeLoadedState extends HomeStates {
  // final List<SliderModel> sliders;

  // GetSlidersLoadedState(this.sliders);
}

class CheckAuctionCodeErrorState extends HomeStates {
  final String error;

  CheckAuctionCodeErrorState(this.error);
}

class GetMazadsInHomeLoadingState extends HomeStates {}

class GetMazadsInHomeLoadedState extends HomeStates {
  // final List<SliderModel> sliders;

  // GetSlidersLoadedState(this.sliders);
}

class GetMazadsInHomeErrorState extends HomeStates {
  final String error;

  GetMazadsInHomeErrorState(this.error);
}

class AddFavLoadingState extends HomeStates {}

class AddFavLoadedState extends HomeStates {}

class AddFavErrorState extends HomeStates {
  final String error;

  AddFavErrorState(this.error);
}

class RemoveFavLoadingState extends HomeStates {}

class RemoveFavLoadedState extends HomeStates {}

class RemoveFavErrorState extends HomeStates {
  final String error;

  RemoveFavErrorState(this.error);
}

class GetMazadDetailsLoadingState extends HomeStates {}

class GetMazadDetailsLoadedState extends HomeStates {
  // final List<SliderModel> sliders;

  // GetSlidersLoadedState(this.sliders);
}

class GetMazadDetailsErrorState extends HomeStates {
  final String error;

  GetMazadDetailsErrorState(this.error);
}

class GetCurrentBidsLoadingState extends HomeStates {}

class GetCurrentBidsLoadedState extends HomeStates {
  final MazadsInHomeModel bids;
  GetCurrentBidsLoadedState(this.bids);
}

class GetCurrentBidsErrorState extends HomeStates {
  final String error;

  GetCurrentBidsErrorState(this.error);
}

class GetAuctionInHomeLoadingState extends HomeStates {}

class GetAuctionInHomeLoadedState extends HomeStates {}

class GetAuctionInHomeErrorState extends HomeStates {
  final String error;

  GetAuctionInHomeErrorState(this.error);
}

class GetAuctionDetailsLoadingState extends HomeStates {}

class GetAuctionDetailsLoadedState extends HomeStates {}

class GetAuctionDetailsErrorState extends HomeStates {
  final String error;

  GetAuctionDetailsErrorState(this.error);
}

class GetCurrentAuctionsLoadingState extends HomeStates {}

class GetCurrentAuctionsLoadedState extends HomeStates {}

class GetCurrentAuctionsErrorState extends HomeStates {
  final String error;

  GetCurrentAuctionsErrorState(this.error);
}

class GetPastAuctionsLoadingState extends HomeStates {}

class GetPastAuctionsLoadedState extends HomeStates {}

class GetPastAuctionsErrorState extends HomeStates {
  final String error;

  GetPastAuctionsErrorState(this.error);
}

class GetFavAuctionsLoadingState extends HomeStates {}

class GetFavAuctionsLoadedState extends HomeStates {}

class GetFavAuctionsErrorState extends HomeStates {
  final String error;

  GetFavAuctionsErrorState(this.error);
}

class GetImageHomeLoadingState extends HomeStates {}

class GetImageHomeLoadedState extends HomeStates {}

class GetImageHomeErrorState extends HomeStates {
  final String error;

  GetImageHomeErrorState(this.error);
}

class GetWinAuctionsLoadingState extends HomeStates {}

class GetWinAuctionsLoadedState extends HomeStates {}

class GetWinAuctionsErrorState extends HomeStates {
  final String error;

  GetWinAuctionsErrorState(this.error);
}

class IncreaseBidLoadingState extends HomeStates {}

class IncreaseBidLoadedState extends HomeStates {}

class IncreaseBidErrorState extends HomeStates {
  final String error;

  IncreaseBidErrorState(this.error);
}

class IncreaseBidFastLoadingState extends HomeStates {}

class IncreaseBidFastLoadedState extends HomeStates {}

class IncreaseBidFastErrorState extends HomeStates {
  final String error;

  IncreaseBidFastErrorState(this.error);
}


class GetWhatsNumLoadingState extends HomeStates {}

class GetWhatsNumLoadedState extends HomeStates {}

class GetWhatsNumErrorState extends HomeStates {
  final String error;

  GetWhatsNumErrorState(this.error);
}


class GetAuctionVideosLoadingState extends HomeStates {}

class GetAuctionVideosLoadedState extends HomeStates {}

class GetAuctionVideosErrorState extends HomeStates {
  final String error;

  GetAuctionVideosErrorState(this.error);
}
