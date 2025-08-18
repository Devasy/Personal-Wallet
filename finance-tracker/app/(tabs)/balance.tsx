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
    if (transactions.length === 0) {
      setBalanceData(null);
      setSummary(null);
      return;
    }

    const sorted = [...transactions].sort((a, b) => new Date(a.date) - new Date(b.date));

    let dailyBalances = {};
    let lastAxisBalance = 0;
    let lastRblBalance = 0;
    let accountBalances = { 'Axis': {}, 'RBL': {} };

    sorted.forEach(t => {
      const date = new Date(t.date).toISOString().split('T')[0];
      
      // Update account specific balances
      if (t.account === 'Axis') {
        lastAxisBalance = t.balance || 0;
        accountBalances.Axis[date] = lastAxisBalance;
      }
      if (t.account === 'RBL') {
        lastRblBalance = t.balance || 0;
        accountBalances.RBL[date] = lastRblBalance;
      }
      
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
            { 
              data: axisValues, 
              color: (opacity = 1) => `rgba(134, 65, 244, ${opacity})`, 
              strokeWidth: 2,
              withDots: false 
            },
            { 
              data: rblValues, 
              color: (opacity = 1) => `rgba(255, 99, 132, ${opacity})`, 
              strokeWidth: 2,
              withDots: false 
            },
            { 
              data: totalValues, 
              color: (opacity = 1) => `rgba(54, 162, 235, ${opacity})`, 
              strokeWidth: 3,
              withDots: true 
            },
        ],
        legend: ["Axis Bank", "RBL Bank", "Total Balance"]
    });

    // Enhanced summary calculations
    const currentAxis = lastAxisBalance;
    const currentRbl = lastRblBalance;
    const currentTotal = currentAxis + currentRbl;
    const maxTotal = Math.max(...totalValues);
    const minTotal = Math.min(...totalValues);
    const maxAxis = Math.max(...axisValues);
    const maxRbl = Math.max(...rblValues);
    const avgTotal = totalValues.reduce((a, b) => a + b, 0) / totalValues.length;
    
    // Calculate trends
    const recentTotal = totalValues.slice(-7); // Last 7 days
    const weeklyTrend = recentTotal.length > 1 ? 
      recentTotal[recentTotal.length - 1] - recentTotal[0] : 0;

    setSummary({
        currentAxis,
        currentRbl,
        currentTotal,
        maxTotal,
        minTotal,
        maxAxis,
        maxRbl,
        avgTotal,
        weeklyTrend,
        daysAnalyzed: labels.length,
        balanceDistribution: {
          axisPercentage: (currentAxis / currentTotal) * 100,
          rblPercentage: (currentRbl / currentTotal) * 100
        }
    });
  };

  useFocusEffect(
    useCallback(() => {
      const loadData = async () => {
        try {
          const transactions = await getTransactions();
          processBalanceData(transactions);
        } catch (error) {
          console.error('Error loading transactions:', error);
          setBalanceData(null);
          setSummary(null);
        }
      };
      loadData();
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
                <ThemedText style={styles.summaryTitle}>💰 Balance Summary</ThemedText>
                <ThemedText>📊 Analysis Period: {summary.daysAnalyzed} days</ThemedText>
                <ThemedText>💳 Current Total Balance: ₹{summary.currentTotal.toFixed(2)}</ThemedText>
                <ThemedText>🏦 Current Axis Balance: ₹{summary.currentAxis.toFixed(2)} ({summary.balanceDistribution.axisPercentage.toFixed(1)}%)</ThemedText>
                <ThemedText>🏦 Current RBL Balance: ₹{summary.currentRbl.toFixed(2)} ({summary.balanceDistribution.rblPercentage.toFixed(1)}%)</ThemedText>
                
                <View style={styles.statsContainer}>
                  <ThemedText style={styles.statTitle}>📈 Historical Stats</ThemedText>
                  <ThemedText>📊 Average Balance: ₹{summary.avgTotal.toFixed(2)}</ThemedText>
                  <ThemedText>🔝 Highest Total: ₹{summary.maxTotal.toFixed(2)}</ThemedText>
                  <ThemedText>📉 Lowest Total: ₹{summary.minTotal.toFixed(2)}</ThemedText>
                  <ThemedText>🏦 Max Axis: ₹{summary.maxAxis.toFixed(2)}</ThemedText>
                  <ThemedText>🏦 Max RBL: ₹{summary.maxRbl.toFixed(2)}</ThemedText>
                </View>
                
                <ThemedText style={[
                  styles.trendText, 
                  summary.weeklyTrend >= 0 ? styles.positiveChange : styles.negativeChange
                ]}>
                  📅 Weekly Trend: {summary.weeklyTrend >= 0 ? '+' : ''}₹{summary.weeklyTrend.toFixed(2)}
                </ThemedText>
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
  },
  statsContainer: {
      marginTop: 12,
      padding: 8,
      backgroundColor: '#f8f9fa',
      borderRadius: 8,
  },
  statTitle: {
      fontSize: 16,
      fontWeight: 'bold',
      marginBottom: 6,
      color: '#495057',
  },
  trendText: {
      fontSize: 16,
      fontWeight: 'bold',
      marginTop: 10,
      padding: 8,
      borderRadius: 6,
      textAlign: 'center',
  },
  positiveChange: {
      backgroundColor: '#d4edda',
      color: '#155724',
  },
  negativeChange: {
      backgroundColor: '#f8d7da',
      color: '#721c24',
  }
});
