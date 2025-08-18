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
    if (spending.length === 0) return;

    const categoryMap = {};
    let totalSpending = 0;

    spending.forEach(t => {
      const category = t.category || 'Uncategorized';
      if (!categoryMap[category]) {
        categoryMap[category] = 0;
      }
      categoryMap[category] += t.amount;
      totalSpending += t.amount;
    });

    const pieData = Object.keys(categoryMap).map((key, index) => ({
      name: key,
      amount: categoryMap[key],
      color: `hsl(${(index * 40) % 360}, 70%, 50%)`,
      legendFontColor: '#7F7F7F',
      legendFontSize: 15,
    }));

    setCategoryData(pieData);

    setSummary({
        totalSpending,
        totalTransactions: spending.length,
        averageTransaction: totalSpending / spending.length,
        topCategory: pieData.sort((a,b) => b.amount - a.amount)[0]
    });
  };

  useFocusEffect(
    useCallback(() => {
      getTransactions(processSpendingData);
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
          />
        ) : (
          <Text>No spending data to analyze.</Text>
        )}
        {summary && (
            <View style={styles.summaryContainer}>
                <ThemedText style={styles.summaryTitle}>Spending Summary</ThemedText>
                <ThemedText>Total Spending: ₹{summary.totalSpending.toFixed(2)}</TheThemedText>
                <ThemedText>Total Transactions: {summary.totalTransactions}</ThemedText>
                <ThemedText>Average Transaction: ₹{summary.averageTransaction.toFixed(2)}</ThemedText>
                {summary.topCategory && <ThemedText>Top Category: {summary.topCategory.name} (₹{summary.topCategory.amount.toFixed(2)})</ThemedText>}
            </View>
        )}
      </ScrollView>
    </ThemedView>
  );
}

const chartConfig = {
    color: (opacity = 1) => `rgba(26, 255, 146, ${opacity})`,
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
  }
});
