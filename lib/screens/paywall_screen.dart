import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/subscription_provider.dart';
import '../widgets/subscription_card.dart';
import 'home_screen.dart';

class PaywallScreen extends StatelessWidget {
  const PaywallScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Colors.deepPurple.shade700,
              Colors.deepPurple.shade300,
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              const SizedBox(height: 20),
              // Заголовок
              const Text(
                'Премиум доступ',
                style: TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Выберите подходящий план',
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.white70,
                ),
              ),
              const SizedBox(height: 40),
              // Карточки подписок
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Column(
                    children: [
                      SubscriptionCard(
                        title: 'Месячная',
                        price: '499 ₽',
                        period: '/месяц',
                        discount: null,
                        color: Colors.purple,
                        onTap: () => _purchaseMonthly(context),
                      ),
                      const SizedBox(height: 16),
                      SubscriptionCard(
                        title: 'Годовая',
                        price: '3990 ₽',
                        period: '/год',
                        discount: 'Скидка 33%',
                        color: Colors.amber,
                        onTap: () => _purchaseYearly(context),
                      ),
                      const SizedBox(height: 24),
                      // Кнопка восстановления
                      TextButton(
                        onPressed: () => _restorePurchases(context),
                        child: const Text(
                          'Восстановить покупки',
                          style: TextStyle(color: Colors.white70),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _purchaseMonthly(BuildContext context) async {
    final provider = context.read<SubscriptionProvider>();
    await provider.purchaseMonthlySubscription();
    
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Подписка оформлена! Добро пожаловать!'),
          backgroundColor: Colors.green,
        ),
      );
      
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const HomeScreen()),
      );
    }
  }

  void _purchaseYearly(BuildContext context) async {
    final provider = context.read<SubscriptionProvider>();
    await provider.purchaseYearlySubscription();
    
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Годовая подписка оформлена! Добро пожаловать!'),
          backgroundColor: Colors.green,
        ),
      );
      
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const HomeScreen()),
      );
    }
  }

  void _restorePurchases(BuildContext context) async {
    final provider = context.read<SubscriptionProvider>();
    await provider.restoreSubscription();
    
    if (context.mounted) {
      if (provider.hasActiveSubscription) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Подписка восстановлена!'),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const HomeScreen()),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Активная подписка не найдена'),
            backgroundColor: Colors.orange,
          ),
        );
      }
    }
  }
}