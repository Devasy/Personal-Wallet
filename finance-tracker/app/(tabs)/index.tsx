import { useState, useCallback } from 'react';
import { StyleSheet, View, Text, FlatList, Button, Pressable, Alert } from 'react-native';
import { Link, useRouter, useFocusEffect } from 'expo-router';
import * as DocumentPicker from 'expo-document-picker';
import * as FileSystem from 'expo-file-system';
import { getTransactions, deleteTransaction, addTransaction, clearAllTransactions } from '../../db/Database';
import { ThemedView } from '@/components/ThemedView';
import { ThemedText } from '@/components/ThemedText';

export default function TransactionsScreen() {
  const [transactions, setTransactions] = useState([]);
  const router = useRouter();

  const loadTransactions = useCallback(async () => {
    const loadedTransactions = await getTransactions();
    setTransactions(loadedTransactions);
  }, []);

  useFocusEffect(
    useCallback(() => {
      loadTransactions();
    }, [loadTransactions])
  );

  const handleDelete = (id) => {
    Alert.alert(
      "Delete Transaction",
      "Are you sure you want to delete this transaction?",
      [
        { text: "Cancel", style: "cancel" },
        { text: "OK", onPress: async () => {
          await deleteTransaction(id);
          loadTransactions();
        }}
      ]
    );
  };

  const handleImport = async () => {
    Alert.alert(
        "Import CSV",
        "This will delete all existing transactions and import from a CSV file. Are you sure?",
        [
            { text: "Cancel", style: "cancel" },
            { text: "OK", onPress: async () => {
                try {
                    const result = await DocumentPicker.getDocumentAsync({ type: 'text/comma-separated-values' });
                    if (result.assets && result.assets.length > 0) {
                        const content = await FileSystem.readAsStringAsync(result.assets[0].uri);
                        await parseAndInsert(content);
                    }
                } catch (err) {
                    console.error("Error picking document: ", err);
                }
            }}
        ]
    )
  };

  const parseAndInsert = async (csvString) => {
    const rows = csvString.split('\n').slice(1); // Skip header row
    await clearAllTransactions();
    for (const row of rows) {
        const columns = row.split(',');
        if (columns.length === 12) {
            const transaction = {
                date: columns[0],
                account: columns[1],
                type: columns[2],
                amount: parseFloat(columns[3]),
                description: columns[4],
                category: columns[5],
                for_whom: columns[6],
                balance: parseFloat(columns[7]),
                is_closed: columns[8] === 'TRUE',
                group_id: columns[9],
                upi_type: columns[10],
                upi_recipient: columns[11],
            };
            await addTransaction(transaction);
        }
    }
    loadTransactions(); // Refresh list after import
  };

  const renderItem = ({ item }) => (
    <Pressable onPress={() => router.push({ pathname: '/edit-transaction', params: { id: item.id } })}>
        <View style={styles.transactionItem}>
            <View style={styles.transactionInfo}>
                <ThemedText style={styles.description}>{item.description || 'No Description'}</ThemedText>
                <ThemedText style={styles.category}>{item.category} - {item.for_whom}</ThemedText>
                <ThemedText style={styles.date}>{new Date(item.date).toLocaleDateString()}</ThemedText>
            </View>
            <View style={styles.transactionActions}>
                <ThemedText style={[styles.amount, item.type === 'credit' ? styles.credit : styles.debit]}>
                    {item.type === 'credit' ? '+' : '-'}₹{item.amount.toFixed(2)}
                </ThemedText>
                <Button title="Delete" onPress={() => handleDelete(item.id)} color="red" />
            </View>
        </View>
    </Pressable>
  );

  return (
    <ThemedView style={styles.container}>
      <View style={styles.buttonContainer}>
        <Link href="/add-transaction" asChild>
          <Button title="Add New Transaction" />
        </Link>
        <Button title="Import from CSV" onPress={handleImport} />
      </View>
      <FlatList
        data={transactions}
        renderItem={renderItem}
        keyExtractor={item => item.id.toString()}
        ListEmptyComponent={<Text>No transactions yet. Add one or import from CSV.</Text>}
      />
    </ThemedView>
  );
}

const styles = StyleSheet.create({
    container: {
      flex: 1,
      padding: 10,
    },
    buttonContainer: {
        flexDirection: 'row',
        justifyContent: 'space-around',
        marginBottom: 10,
    },
    transactionItem: {
      flexDirection: 'row',
      justifyContent: 'space-between',
      alignItems: 'center',
      padding: 15,
      borderBottomWidth: 1,
      borderBottomColor: '#ccc',
      backgroundColor: '#f9f9f9',
      marginVertical: 5,
      borderRadius: 5,
    },
    transactionInfo: {
      flex: 1,
    },
    description: {
      fontSize: 16,
      fontWeight: 'bold',
    },
    category: {
      fontSize: 14,
      color: '#666',
    },
    date: {
        fontSize: 12,
        color: '#999',
    },
    transactionActions: {
        alignItems: 'flex-end',
    },
    amount: {
      fontSize: 16,
      fontWeight: 'bold',
      marginBottom: 5,
    },
    credit: {
      color: 'green',
    },
    debit: {
      color: 'red',
    },
  });
