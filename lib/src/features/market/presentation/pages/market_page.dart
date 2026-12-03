import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../bloc/market_bloc.dart';
import '../bloc/market_state.dart';

class MarketPage extends StatelessWidget {
  const MarketPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: BlocConsumer<MarketBloc, MarketState>(
        listener: (context, state) {},

        builder: (context, state) {
          if (state is MarketLive) {
            return StreamBuilder(
              stream: state.stockStream,
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return Center(child: Text(snapshot.error.toString()));
                }

                if (snapshot.connectionState == ConnectionState.waiting) {
                  return Center(child: CircularProgressIndicator());
                }

                if (snapshot.hasData) {
                  return Center(child: Text(snapshot.data.toString()));
                }

                return Center(child: Text("Something went wrong"));
              },
            );
          }

          return Center(child: Text("market"));
        },
      ),
    );
  }
}
