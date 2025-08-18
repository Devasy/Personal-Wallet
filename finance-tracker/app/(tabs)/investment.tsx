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

    if (income.length === 0 && investments.length === 0) {
      setInvestmentData(null);
      setSummary(null);
      return;
    }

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
    const expected40 = labels.map(l => monthlyData[l].income * 0.4);

    setInvestmentData({
        labels: labels.map(l => l.substring(5)), // MM format
        datasets: [
          {
            data: actualInvestments,
            color: (opacity = 1) => `rgba(34, 139, 34, ${opacity})`, // Forest Green
            strokeWidth: 2
          },
          {
            data: expected30,
            color: (opacity = 1) => `rgba(255, 165, 0, ${opacity})`, // Orange
            strokeWidth: 2
          },
          {
            data: expected40,
            color: (opacity = 1) => `rgba(220, 20, 60, ${opacity})`, // Crimson
            strokeWidth: 2
          }
        ],
        legend: ["Actual Investment", "30% Target", "40% Target"]
    });

    const totalIncome = income.reduce((sum, t) => sum + t.amount, 0);
    const totalInvestment = investments.reduce((sum, t) => sum + t.amount, 0);
    const investmentRate = totalIncome > 0 ? (totalInvestment / totalIncome) * 100 : 0;
    
    // Calculate cumulative data
    const cumulativeActual = actualInvestments.reduce((acc, val, i) => {
      acc.push((acc[i-1] || 0) + val);
      return acc;
    }, []);
    const cumulative30Target = expected30.reduce((acc, val, i) => {
      acc.push((acc[i-1] || 0) + val);
      return acc;
    }, []);

    const gap30 = cumulative30Target[cumulative30Target.length - 1] - cumulativeActual[cumulativeActual.length - 1];

    setSummary({
        totalIncome,
        totalInvestment,
        investmentRate,
        targetMet: investmentRate >= 30,
        excellentTarget: investmentRate >= 40,
        gap30,
        monthsAnalyzed: labels.length,
        avgMonthlyInvestment: totalInvestment / labels.length,
        avgMonthlyIncome: totalIncome / labels.length
    });
  };

  useFocusEffect(
    useCallback(() => {
      const loadData = async () => {
        try {
          const transactions = await getTransactions();
          processInvestmentData(transactions);
        } catch (error) {
          console.error('Error loading transactions:', error);
          setInvestmentData(null);
          setSummary(null);
        }
      };
      loadData();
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
            yAxisSuffix=""
            chartConfig={chartConfig}
            verticalLabelRotation={30}
            showBarTops={false}
            withInnerLines={false}
            style={styles.chart}
          />
        ) : (
          <Text>Loading chart...</Text>
        )}
        {summary && (
            <View style={styles.summaryContainer}>
                <ThemedText style={styles.summaryTitle}>Investment Summary</ThemedText>
                <ThemedText>📊 Analysis Period: {summary.monthsAnalyzed} months</ThemedText>
                <ThemedText>💰 Total Income: ₹{summary.totalIncome.toFixed(2)}</ThemedText>
                <ThemedText>📈 Total Investment: ₹{summary.totalInvestment.toFixed(2)}</ThemedText>
                <ThemedText>📊 Investment Rate: {summary.investmentRate.toFixed(1)}%</ThemedText>
                <ThemedText>📅 Avg Monthly Income: ₹{summary.avgMonthlyIncome.toFixed(2)}</ThemedText>
                <ThemedText>📅 Avg Monthly Investment: ₹{summary.avgMonthlyInvestment.toFixed(2)}</ThemedText>
                
                {summary.excellentTarget ? (
                  <ThemedText style={styles.targetExcellent}>
                    🎉 Excellent! You're exceeding the 40% target!
                  </ThemedText>
                ) : summary.targetMet ? (
                  <ThemedText style={styles.targetMet}>
                    ✅ Good! Target of 30% met. Aim for 40% next!
                  </ThemedText>
                ) : (
                  <View>
                    <ThemedText style={styles.targetNotMet}>
                      ⚠️ Target of 30% not met.
                    </ThemedText>
                    {summary.gap30 > 0 && (
                      <ThemedText style={styles.gapText}>
                        💡 Gap to 30% target: ₹{summary.gap30.toFixed(2)}
                      </ThemedText>
                    )}
                  </View>
                )}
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
  targetMet: {
      color: 'green',
      fontWeight: 'bold',
      marginTop: 8,
  },
  targetNotMet: {
      color: 'red',
      fontWeight: 'bold',
      marginTop: 8,
  },
  targetExcellent: {
      color: '#FFD700',
      fontWeight: 'bold',
      marginTop: 8,
      backgroundColor: '#1e8449',
      padding: 8,
      borderRadius: 5,
  },
  gapText: {
      color: '#FF6B35',
      fontWeight: '600',
      marginTop: 4,
      fontStyle: 'italic',
  }
});
