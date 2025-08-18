import { useState, useCallback } from 'react';
import { StyleSheet, View, Text, ScrollView, Dimensions } from 'react-native';
import { useFocusEffect } from 'expo-router';
import { getTransactions } from '../../db/Database';
import { ThemedView } from '@/components/ThemedView';
import { ThemedText } from '@/components/ThemedText';
import { BarChart } from 'react-native-chart-kit';

export default function InvestmentScreen() {
  const [investmentData, setInvestmentData] = useState(null);
  const [summary, setSummary] = useState(null);

  const processInvestmentData = (transactions) => {
    const income = transactions.filter(t => t.category === 'Income' && t.for_whom === 'Self' && t.type === 'credit');
    const investments = transactions.filter(t => t.category === 'Investment' && t.for_whom === 'Self' && t.type === 'debit');

    if (income.length === 0 && investments.length === 0) return;

    const monthlyData = {};

    income.forEach(t => {
      const month = new Date(t.date).toISOString().slice(0, 7);
      if (!monthlyData[month]) monthlyData[month] = { income: 0, investment: 0 };
      monthlyData[month].income += t.amount;
    });

    investments.forEach(t => {
        const month = new Date(t.date).toISOString().slice(0, 7);
        if (!monthlyData[month]) monthlyData[month] = { income: 0, investment: 0 };
        monthlyData[month].investment += t.amount;
    });

    const labels = Object.keys(monthlyData).sort();
    const actualInvestments = labels.map(l => monthlyData[l].investment);
    const expected30 = labels.map(l => monthlyData[l].income * 0.3);

    setInvestmentData({
        labels: labels.map(l => l.substring(5)), // MM format
        datasets: [{ data: actualInvestments }, { data: expected30 }],
    });

    const totalIncome = income.reduce((sum, t) => sum + t.amount, 0);
    const totalInvestment = investments.reduce((sum, t) => sum + t.amount, 0);
    const investmentRate = totalIncome > 0 ? (totalInvestment / totalIncome) * 100 : 0;

    setSummary({
        totalIncome,
        totalInvestment,
        investmentRate,
        targetMet: investmentRate >= 30,
    });
  };

  useFocusEffect(
    useCallback(() => {
      getTransactions(processInvestmentData);
    }, [])
  );

  return (
    <ThemedView style={styles.container}>
      <ScrollView>
        <ThemedText style={styles.title}>Investment Analysis</ThemedText>
        {investmentData ? (
          <BarChart
            data={investmentData}
            width={Dimensions.get('window').width - 20}
            height={220}
            yAxisLabel="₹"
            chartConfig={chartConfig}
            verticalLabelRotation={30}
          />
        ) : (
          <Text>Loading chart...</Text>
        )}
        {summary && (
            <View style={styles.summaryContainer}>
                <ThemedText style={styles.summaryTitle}>Investment Summary</ThemedText>
                <ThemedText>Total Income: ₹{summary.totalIncome.toFixed(2)}</ThemedText>
                <ThemedText>Total Investment: ₹{summary.totalInvestment.toFixed(2)}</ThemedText>
                <ThemedText>Overall Investment Rate: {summary.investmentRate.toFixed(2)}%</ThemedText>
                <ThemedText style={summary.targetMet ? styles.targetMet : styles.targetNotMet}>
                    {summary.targetMet ? '✅ Target of 30% met!' : '⚠️ Target of 30% not met.'}
                </ThemedText>
            </View>
        )}
      </ScrollView>
    </ThemedView>
  );
}

const chartConfig = {
    backgroundColor: '#023047',
    backgroundGradientFrom: '#023047',
    backgroundGradientTo: '#023047',
    color: (opacity = 1) => `rgba(255, 255, 255, ${opacity})`,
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
  },
  targetMet: {
      color: 'green',
      fontWeight: 'bold',
  },
  targetNotMet: {
      color: 'red',
      fontWeight: 'bold',
  }
});
