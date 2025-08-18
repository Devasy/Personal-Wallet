import { useState, useEffect, useCallback } from 'react';
import { StyleSheet, View, Text, ScrollView, Dimensions } from 'react-native';
import { useFocusEffect } from 'expo-router';
import { getTransactions } from '../../db/Database';
import { ThemedView } from '@/components/ThemedView';
import { ThemedText } from '@/components/ThemedText';
import { LineChart } from 'react-native-chart-kit';

export default function BalanceScreen() {
  const [balanceData, setBalanceData] = useState(null);
  const [summary, setSummary] = useState(null);

  const processBalanceData = (transactions) => {
    if (transactions.length === 0) return;

    const sorted = [...transactions].sort((a, b) => new Date(a.date) - new Date(b.date));

    let dailyBalances = {};
    let lastAxisBalance = 0;
    let lastRblBalance = 0;

    sorted.forEach(t => {
      const date = new Date(t.date).toISOString().split('T')[0];
      if (t.account === 'Axis') lastAxisBalance = t.balance;
      if (t.account === 'RBL') lastRblBalance = t.balance;
      dailyBalances[date] = {
        axis: lastAxisBalance,
        rbl: lastRblBalance,
        total: lastAxisBalance + lastRblBalance,
      };
    });

    const labels = Object.keys(dailyBalances).sort();
    const axisValues = labels.map(l => dailyBalances[l].axis);
    const rblValues = labels.map(l => dailyBalances[l].rbl);
    const totalValues = labels.map(l => dailyBalances[l].total);

    setBalanceData({
        labels: labels.map(l => l.substring(5)), // MM-DD format
        datasets: [
            { data: axisValues, color: (opacity = 1) => `rgba(134, 65, 244, ${opacity})`, strokeWidth: 2 },
            { data: rblValues, color: (opacity = 1) => `rgba(255, 99, 132, ${opacity})`, strokeWidth: 2 },
            { data: totalValues, color: (opacity = 1) => `rgba(54, 162, 235, ${opacity})`, strokeWidth: 2 },
        ],
        legend: ["Axis", "RBL", "Total"]
    });

    setSummary({
        currentAxis: lastAxisBalance,
        currentRbl: lastRblBalance,
        currentTotal: lastAxisBalance + lastRblBalance,
        maxTotal: Math.max(...totalValues),
        minTotal: Math.min(...totalValues),
    });
  };

  useFocusEffect(
    useCallback(() => {
      getTransactions(processBalanceData);
    }, [])
  );

  return (
    <ThemedView style={styles.container}>
      <ScrollView>
        <ThemedText style={styles.title}>Balance Overview</ThemedText>
        {balanceData ? (
          <LineChart
            data={balanceData}
            width={Dimensions.get('window').width - 20}
            height={220}
            chartConfig={chartConfig}
            bezier
            style={styles.chart}
          />
        ) : (
          <Text>Loading chart...</Text>
        )}
        {summary && (
            <View style={styles.summaryContainer}>
                <ThemedText style={styles.summaryTitle}>Summary</ThemedText>
                <ThemedText>Current Total Balance: ₹{summary.currentTotal.toFixed(2)}</ThemedText>
                <ThemedText>Current Axis Balance: ₹{summary.currentAxis.toFixed(2)}</ThemedText>
                <ThemedText>Current RBL Balance: ₹{summary.currentRbl.toFixed(2)}</ThemedText>
                <ThemedText>Highest Total Balance: ₹{summary.maxTotal.toFixed(2)}</ThemedText>
                <ThemedText>Lowest Total Balance: ₹{summary.minTotal.toFixed(2)}</ThemedText>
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
    decimalPlaces: 2,
    color: (opacity = 1) => `rgba(255, 255, 255, ${opacity})`,
    labelColor: (opacity = 1) => `rgba(255, 255, 255, ${opacity})`,
    style: {
      borderRadius: 16,
    },
    propsForDots: {
      r: '6',
      strokeWidth: '2',
      stroke: '#ffa726',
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
  }
});
