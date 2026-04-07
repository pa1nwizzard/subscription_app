import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/subscription_provider.dart';
import '../models/subscription_model.dart';
import 'paywall_screen.dart';
import 'onboarding_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Главная'),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.info),
            onPressed: () => _showSubscriptionInfo(context),
            tooltip: 'Информация о подписке',
          ),
          // Кнопка для перехода в магазин (покупка/продление подписки)
          IconButton(
            icon: const Icon(Icons.shopping_cart),
            onPressed: () => _goToPaywall(context),
            tooltip: 'Купить подписку',
          ),
          // Кнопка сброса подписки (только для тестирования)
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => _showResetConfirmation(context),
            tooltip: 'Сбросить подписку (тест)',
          ),
        ],
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Colors.deepPurple.shade50,
              Colors.white,
            ],
          ),
        ),
        child: const PremiumContent(),
      ),
    );
  }

  void _showSubscriptionInfo(BuildContext context) {
    final provider = context.read<SubscriptionProvider>();
    final sub = provider.subscription;
    
    if (sub != null) {
      showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Информация о подписке'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Тип: ${sub.type == SubscriptionType.monthly ? "Месячная" : "Годовая"}'),
              const SizedBox(height: 8),
              Text('Дата покупки: ${_formatDate(sub.purchaseDate)}'),
              const SizedBox(height: 8),
              Text('Действует до: ${_formatDate(sub.expiryDate)}'),
              const SizedBox(height: 8),
              Text('Статус: ${sub.isExpired ? "Истекла" : "Активна"}'),
              const SizedBox(height: 16),
              if (sub.isExpired)
                ElevatedButton(
                  onPressed: () {
                    Navigator.pop(ctx);
                    _goToPaywall(context);
                  },
                  child: const Text('Продлить подписку'),
                ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Закрыть'),
            ),
          ],
        ),
      );
    } else {
      // Если нет подписки (хотя по логике она должна быть)
      showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Нет активной подписки'),
          content: const Text('У вас нет активной подписки. Хотите приобрести?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Отмена'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(ctx);
                _goToPaywall(context);
              },
              child: const Text('Купить'),
            ),
          ],
        ),
      );
    }
  }

  void _showResetConfirmation(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Сброс подписки'),
        content: const Text(
          'Вы уверены, что хотите сбросить подписку?\n\n'
          'Это действие:\n'
          '• Удалит информацию о текущей подписке\n'
          '• Потребует повторной покупки при следующем запуске\n'
          '• Используется только для тестирования',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Отмена'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx);
              _resetSubscription(context);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            child: const Text('Сбросить'),
          ),
        ],
      ),
    );
  }

  Future<void> _resetSubscription(BuildContext context) async {
    final provider = context.read<SubscriptionProvider>();
    await provider.resetSubscription();
    
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Подписка сброшена! Приложение будет перезапущено.'),
          backgroundColor: Colors.orange,
          duration: Duration(seconds: 2),
        ),
      );
      
      // Небольшая задержка перед перезапуском
      await Future.delayed(const Duration(seconds: 1));
      
      if (context.mounted) {
        // Перезапускаем приложение, показывая онбординг
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const OnboardingScreen()),
        );
      }
    }
  }

  void _goToPaywall(BuildContext context) {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const PaywallScreen()),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day}.${date.month}.${date.year}';
  }
}

class PremiumContent extends StatelessWidget {
  const PremiumContent({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<SubscriptionProvider>(context);
    final subscription = provider.subscription;
    final isExpired = subscription?.isExpired ?? true;
    
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // Предупреждение об истекшей подписке
        if (isExpired)
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.orange.shade100,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.orange.shade300),
            ),
            child: Row(
              children: [
                const Icon(Icons.warning, color: Colors.orange, size: 30),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Подписка истекла!',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Ваша подписка больше не активна. Пожалуйста, продлите её для доступа ко всем функциям.',
                        style: TextStyle(color: Colors.grey.shade700),
                      ),
                    ],
                  ),
                ),
                ElevatedButton(
                  onPressed: () {
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(builder: (_) => const PaywallScreen()),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.orange,
                    foregroundColor: Colors.white,
                  ),
                  child: const Text('Продлить'),
                ),
              ],
            ),
          ),
        
        if (isExpired) const SizedBox(height: 24),
        
        // Приветственная карточка
        Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: isExpired 
                  ? [Colors.grey, Colors.grey.shade300]
                  : [Colors.deepPurple, Colors.deepPurple.shade300],
            ),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            children: [
              Icon(
                isExpired ? Icons.sentiment_dissatisfied : Icons.celebration,
                size: 50,
                color: Colors.white,
              ),
              const SizedBox(height: 16),
              Text(
                isExpired ? 'Подписка истекла' : 'Поздравляем!',
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                isExpired 
                    ? 'Чтобы продолжить пользоваться приложением, необходимо продлить подписку'
                    : 'У вас есть премиум доступ ко всем функциям приложения',
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.white70),
              ),
              if (isExpired) ...[
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () {
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(builder: (_) => const PaywallScreen()),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: Colors.deepPurple,
                  ),
                  child: const Text('Купить подписку'),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 24),
        
        // Список преимуществ
        const Text(
          'Премиум возможности:',
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 16),
        _buildFeatureItem(Icons.bolt, 'Неограниченный доступ', isExpired),
        _buildFeatureItem(Icons.videocam, 'Эксклюзивный контент', isExpired),
        _buildFeatureItem(Icons.download, 'Скачивание материалов', isExpired),
        _buildFeatureItem(Icons.support_agent, 'Приоритетная поддержка', isExpired),
        _buildFeatureItem(Icons.adb, 'Без рекламы', isExpired),
        
        const SizedBox(height: 24),
        
        // Пример контента
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.grey.shade100,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                '🔥 Популярный контент',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              _buildContentItem('Как достичь успеха в Flutter', '2,500 просмотров', isExpired),
              const Divider(),
              _buildContentItem('10 советов для разработчиков', '1,800 просмотров', isExpired),
              const Divider(),
              _buildContentItem('Продвинутые техники программирования', '3,200 просмотров', isExpired),
            ],
          ),
        ),
        
        // Кнопка для перехода в магазин (внизу страницы)
        const SizedBox(height: 24),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: ElevatedButton.icon(
            onPressed: () {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (_) => const PaywallScreen()),
              );
            },
            icon: const Icon(Icons.shopping_cart),
            label: Text(isExpired ? 'Купить подписку' : 'Продлить подписку'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.deepPurple,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ),
        
        // Тестовая кнопка сброса подписки (для разработки)
        const SizedBox(height: 16),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: OutlinedButton.icon(
            onPressed: () => _showResetConfirmation(context),
            icon: const Icon(Icons.delete_sweep, color: Colors.red),
            label: const Text(
              'Сбросить подписку (тест)',
              style: TextStyle(color: Colors.red),
            ),
            style: OutlinedButton.styleFrom(
              side: const BorderSide(color: Colors.red),
              padding: const EdgeInsets.symmetric(vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ),
      ],
    );
  }

  void _showResetConfirmation(BuildContext context) {
    final provider = Provider.of<SubscriptionProvider>(context, listen: false);
    
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Сброс подписки'),
        content: const Text(
          'Вы уверены, что хотите сбросить подписку?\n\n'
          'Это действие:\n'
          '• Удалит информацию о текущей подписке\n'
          '• Потребует повторной покупки при следующем запуске\n'
          '• Используется только для тестирования',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Отмена'),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(ctx);
              await provider.resetSubscription();
              
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Подписка сброшена! Приложение будет перезапущено.'),
                    backgroundColor: Colors.orange,
                    duration: Duration(seconds: 2),
                  ),
                );
                
                await Future.delayed(const Duration(seconds: 1));
                
                if (context.mounted) {
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(builder: (_) => const OnboardingScreen()),
                  );
                }
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            child: const Text('Сбросить'),
          ),
        ],
      ),
    );
  }

  Widget _buildFeatureItem(IconData icon, String text, bool isLocked) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Icon(
            isLocked ? Icons.lock : icon,
            color: isLocked ? Colors.grey : Colors.deepPurple,
            size: 28,
          ),
          const SizedBox(width: 16),
          Text(
            text,
            style: TextStyle(
              fontSize: 16,
              color: isLocked ? Colors.grey : Colors.black87,
              decoration: isLocked ? TextDecoration.lineThrough : null,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContentItem(String title, String views, bool isLocked) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    fontSize: 16,
                    color: isLocked ? Colors.grey : Colors.black87,
                    decoration: isLocked ? TextDecoration.lineThrough : null,
                  ),
                ),
              ),
              if (isLocked) const Icon(Icons.lock, size: 16, color: Colors.grey),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            views,
            style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
          ),
        ],
      ),
    );
  }
}