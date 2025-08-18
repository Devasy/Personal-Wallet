import { useState, useCallback } from 'react';
import { StyleSheet, View, Text, ScrollView, Dimensions } from 'react-native';
import { useFocusEffect } from 'expo-router';
import { getTransactions } from '../../db/Database';
import { ThemedView } from '@/components/ThemedView';
import { ThemedText } from '@/components/ThemedText';
import { PieChart } from 'react-native-chart-kit';

export default function SpendingScreen() {
  const [categoryData, setCategoryData] = useState([]);
  const [summary, setSummary] = useState(null);

  const processSpendingData = (transactions) => {
    const spending = transactions.filter(t => t.type === 'debit' && !t.is_closed);
    if (spending.length === 0) {
      setCategoryData([]);
      setSummary(null);
      return;
    }

    const categoryMap = {};
    const forWhomMap = {};
    const monthlySpending = {};
    let totalSpending = 0;

    spending.forEach(t => {
      const category = t.category || 'Uncategorized';
      const forWhom = t.for_whom || 'Unknown';
      const month = new Date(t.date).toISOString().slice(0, 7);

      // Category analysis
      if (!categoryMap[category]) {
        categoryMap[category] = { total: 0, count: 0, transactions: [] };
      }
      categoryMap[category].total += t.amount;
      categoryMap[category].count += 1;
      categoryMap[category].transactions.push(t);

      // For whom analysis
      if (!forWhomMap[forWhom]) {
        forWhomMap[forWhom] = 0;
      }
      forWhomMap[forWhom] += t.amount;

      // Monthly analysis
      if (!monthlySpending[month]) {
        monthlySpending[month] = 0;
      }
      monthlySpending[month] += t.amount;

      totalSpending += t.amount;
    });

    // Generate better colors
    const generateColor = (index, total) => {
      const hue = (index * 360 / total) % 360;
      return `hsl(${hue}, 70%, 50%)`;
    };

    const categories = Object.keys(categoryMap);
    const pieData = categories.map((key, index) => ({
      name: key,
      amount: categoryMap[key].total,
      color: generateColor(index, categories.length),
      legendFontColor: '#7F7F7F',
      legendFontSize: 12,
    }));

    // Sort by amount for better visualization
    pieData.sort((a, b) => b.amount - a.amount);

    setCategoryData(pieData);

    // Enhanced summary
    const topCategory = pieData[0];
    const avgTransaction = totalSpending / spending.length;
    const monthsWithSpending = Object.keys(monthlySpending).length;
    const avgMonthlySpending = totalSpending / monthsWithSpending;

    // Top spenders by For_Whom
    const topForWhom = Object.entries(forWhomMap)
      .sort(([,a], [,b]) => b - a)
      .slice(0, 3);

    setSummary({
        totalSpending,
        totalTransactions: spending.length,
        averageTransaction: avgTransaction,
        topCategory,
        monthsAnalyzed: monthsWithSpending,
        avgMonthlySpending,
        topForWhom,
        categoriesCount: categories.length
    });
  };

  useFocusEffect(
    useCallback(() => {
      const loadData = async () => {
        try {
          const transactions = await getTransactions();
          processSpendingData(transactions);
        } catch (error) {
          console.error('Error loading transactions:', error);
          setCategoryData([]);
          setSummary(null);
        }
      };
      loadData();
    }, [])
  );

  return (
    <ThemedView style={styles.container}>
      <ScrollView>
        <ThemedText style={styles.title}>Spending Analysis</ThemedText>
        {categoryData.length > 0 ? (
          <PieChart
            data={categoryData}
            width={Dimensions.get('window').width - 20}
            height={220}
            chartConfig={chartConfig}
            accessor={"amount"}
            backgroundColor={"transparent"}
            paddingLeft={"15"}
            absolute
            hasLegend={true}
            style={styles.chart}
          />
        ) : (
          <Text>No spending data to analyze.</Text>
        )}
        {summary && (
            <View style={styles.summaryContainer}>
                <ThemedText style={styles.summaryTitle}>💳 Spending Summary</ThemedText>
                <ThemedText>📊 Analysis Period: {summary.monthsAnalyzed} months</ThemedText>
                <ThemedText>💰 Total Spending: ₹{summary.totalSpending.toFixed(2)}</ThemedText>
                <ThemedText>📈 Total Transactions: {summary.totalTransactions}</ThemedText>
                <ThemedText>📅 Avg Monthly Spending: ₹{summary.avgMonthlySpending.toFixed(2)}</ThemedText>
                <ThemedText>🎯 Avg Transaction: ₹{summary.averageTransaction.toFixed(2)}</ThemedText>
                <ThemedText>📂 Categories: {summary.categoriesCount}</ThemedText>
                
                {summary.topCategory && (
                  <ThemedText style={styles.topCategoryText}>
                    🏆 Top Category: {summary.topCategory.name} (₹{summary.topCategory.amount.toFixed(2)})
                  </ThemedText>
                )}
                
                {summary.topForWhom && summary.topForWhom.length > 0 && (
                  <View style={styles.forWhomContainer}>
                    <ThemedText style={styles.forWhomTitle}>👥 Top Spenders:</ThemedText>
                    {summary.topForWhom.map(([person, amount], index) => (
                      <ThemedText key={person} style={styles.forWhomItem}>
                        {index + 1}. {person}: ₹{amount.toFixed(2)}
                      </ThemedText>
                    ))}
                  </View>
                )}
            </View>
        )}
      </ScrollView>
    </ThemedView>
  );
}

const chartConfig = {
    backgroundColor: '#e26a00',
    backgroundGradientFrom: '#fb8c00',
    backgroundGradientTo: '#ffa726',
    decimalPlaces: 0,
    color: (opacity = 1) => `rgba(26, 255, 146, ${opacity})`,
    labelColor: (opacity = 1) => `rgba(255, 255, 255, ${opacity})`,
    style: {
      borderRadius: 16,
    },
  };

const styles = StyleSheet.create({
  container: {
    flex: 1,
    padding: 10,
  },
  title: {
    fontSize: 24,
    fontWeight: 'bold',
    marginBottom: 20,
    textAlign: 'center',
  },
  chart: {
    marginVertical: 8,
    borderRadius: 16,
  },
  summaryContainer: {
    marginTop: 20,
    padding: 15,
    backgroundColor: '#f0f0f0',
    borderRadius: 10,
  },
  summaryTitle: {
      fontSize: 18,
      fontWeight: 'bold',
      marginBottom: 10,
  },
  topCategoryText: {
      color: '#2E8B57',
      fontWeight: 'bold',
      marginTop: 8,
  },
  forWhomContainer: {
      marginTop: 12,
      padding: 8,
      backgroundColor: '#f8f9fa',
      borderRadius: 8,
  },
  forWhomTitle: {
      fontSize: 16,
      fontWeight: 'bold',
      marginBottom: 6,
      color: '#495057',
  },
  forWhomItem: {
      fontSize: 14,
      marginLeft: 8,
      marginBottom: 2,
      color: '#6c757d',
  }
});
