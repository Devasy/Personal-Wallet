import { useState, useCallback } from 'react';
import { StyleSheet, View, Text, FlatList, Pressable, Alert, SafeAreaView } from 'react-native';
import { Link, useRouter, useFocusEffect } from 'expo-router';
import * as DocumentPicker from 'expo-document-picker';
import * as FileSystem from 'expo-file-system';
import { getTransactions, deleteTransaction, addTransaction, clearAllTransactions } from '../../db/Database';
import { ThemedView } from '@/components/ThemedView';
import { ThemedText } from '@/components/ThemedText';
import { Colors } from '@/constants/Colors';
import { useColorScheme } from '@/hooks/useColorScheme';

export default function TransactionsScreen() {
  const [transactions, setTransactions] = useState([]);
  const router = useRouter();
  const colorScheme = useColorScheme();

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
        <View style={[styles.transactionItem, { backgroundColor: Colors[colorScheme ?? 'light'].surface }]}>
            <View style={styles.transactionInfo}>
                <ThemedText style={styles.description}>{item.description || 'No Description'}</ThemedText>
                <ThemedText style={styles.category}>{item.category} - {item.for_whom}</ThemedText>
                <ThemedText style={styles.date}>{new Date(item.date).toLocaleDateString()}</ThemedText>
            </View>
            <View style={styles.transactionActions}>
                <ThemedText style={[styles.amount, item.type === 'credit' ? styles.credit : styles.debit]}>
                    {item.type === 'credit' ? '+' : '-'}₹{item.amount.toFixed(2)}
                </ThemedText>
                <Pressable onPress={() => handleDelete(item.id)} style={styles.deleteButton}>
                    <ThemedText style={styles.deleteButtonText}>Delete</ThemedText>
                </Pressable>
            </View>
        </View>
    </Pressable>
  );

  return (
    <SafeAreaView style={[styles.safeArea, { backgroundColor: Colors[colorScheme ?? 'light'].background }]}>
        <ThemedView style={[styles.container, { backgroundColor: Colors[colorScheme ?? 'light'].background }]}>
        <View style={styles.header}>
            <ThemedText type="title">Transactions</ThemedText>
        </View>
        <View style={styles.buttonContainer}>
            <Link href="/add-transaction" asChild>
              <Pressable style={styles.button}>
                <ThemedText style={styles.buttonText}>Add New Transaction</ThemedText>
              </Pressable>
            </Link>
            <Pressable style={styles.button} onPress={handleImport}>
                <ThemedText style={styles.buttonText}>Import from CSV</ThemedText>
            </Pressable>
        </View>
        <FlatList
            data={transactions}
            renderItem={renderItem}
            keyExtractor={item => item.id.toString()}
            ListEmptyComponent={<View style={styles.emptyListContainer}><ThemedText>No transactions yet.</ThemedText></View>}
            contentContainerStyle={styles.listContentContainer}
        />
        </ThemedView>
    </SafeAreaView>
  );
}

const styles = StyleSheet.create({
    safeArea: {
        flex: 1,
    },
    container: {
      flex: 1,
      paddingHorizontal: 16,
      paddingTop: 16,
    },
    header: {
        marginBottom: 16,
    },
    buttonContainer: {
        flexDirection: 'row',
        justifyContent: 'space-between',
        marginBottom: 16,
    },
    button: {
        backgroundColor: Colors.light.tint,
        paddingVertical: 12,
        paddingHorizontal: 20,
        borderRadius: 8,
        alignItems: 'center',
        justifyContent: 'center',
    },
    buttonText: {
        color: 'white',
        fontSize: 16,
        fontWeight: '600',
    },
    transactionItem: {
      flexDirection: 'row',
      justifyContent: 'space-between',
      alignItems: 'center',
      padding: 16,
      marginVertical: 8,
      borderRadius: 8,
      elevation: 1,
      shadowOffset: { width: 0, height: 1 },
      shadowOpacity: 0.1,
      shadowRadius: 2,
    },
    transactionInfo: {
      flex: 1,
      marginRight: 16,
    },
    description: {
      fontSize: 16,
      fontWeight: '600',
    },
    category: {
      fontSize: 14,
      opacity: 0.8,
      marginTop: 4,
    },
    date: {
        fontSize: 12,
        opacity: 0.6,
        marginTop: 4,
    },
    transactionActions: {
        alignItems: 'flex-end',
    },
    amount: {
      fontSize: 18,
      fontWeight: '700',
      marginBottom: 8,
    },
    credit: {
      color: '#2e7d32', // A darker green
    },
    debit: {
      color: '#c62828', // A darker red
    },
    deleteButton: {
        backgroundColor: '#ef5350',
        paddingVertical: 6,
        paddingHorizontal: 12,
        borderRadius: 6,
    },
    deleteButtonText: {
        color: 'white',
        fontSize: 12,
        fontWeight: '500',
    },
    emptyListContainer: {
        flex: 1,
        justifyContent: 'center',
        alignItems: 'center',
        marginTop: 50,
    },
    listContentContainer: {
        paddingBottom: 32,
    }
  });
