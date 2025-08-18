import { useState, useEffect } from 'react';
import { StyleSheet, View, Button, TextInput, Switch, Text, ScrollView, Alert } from 'react-native';
import { useRouter, useLocalSearchParams } from 'expo-router';
import { getTransactionById, updateTransaction } from '../db/Database';
import { ThemedView } from '@/components/ThemedView';
import { ThemedText } from '@/components/ThemedText';

export default function EditTransactionScreen() {
  const { id } = useLocalSearchParams();
  const [transaction, setTransaction] = useState(null);

  const [date, setDate] = useState('');
  const [account, setAccount] = useState('');
  const [type, setType] = useState('debit');
  const [amount, setAmount] = useState('');
  const [description, setDescription] = useState('');
  const [category, setCategory] = useState('');
  const [forWhom, setForWhom] = useState('');
  const [balance, setBalance] = useState('');
  const [isClosed, setIsClosed] = useState(false);
  const [groupId, setGroupId] = useState('');
  const [upiType, setUpiType] = useState('');
  const [upiRecipient, setUpiRecipient] = useState('');

  const router = useRouter();

  useEffect(() => {
    const loadTransaction = async () => {
        if (id) {
            const fetchedTransaction = await getTransactionById(parseInt(id));
            if (fetchedTransaction) {
                setTransaction(fetchedTransaction);
                setDate(fetchedTransaction.date);
                setAccount(fetchedTransaction.account);
                setType(fetchedTransaction.type);
                setAmount(fetchedTransaction.amount.toString());
                setDescription(fetchedTransaction.description);
                setCategory(fetchedTransaction.category);
                setForWhom(fetchedTransaction.for_whom);
                setBalance(fetchedTransaction.balance ? fetchedTransaction.balance.toString() : '');
                setIsClosed(fetchedTransaction.is_closed === 1);
                setGroupId(fetchedTransaction.group_id);
                setUpiType(fetchedTransaction.upi_type);
                setUpiRecipient(fetchedTransaction.upi_recipient);
            }
        }
    };
    loadTransaction();
  }, [id]);

  const handleUpdate = async () => {
    const updatedTransaction = {
      date,
      account,
      type,
      amount: parseFloat(amount) || 0,
      description,
      category,
      for_whom: forWhom,
      balance: parseFloat(balance) || 0,
      is_closed: isClosed,
      group_id: groupId,
      upi_type: upiType,
      upi_recipient: upiRecipient,
    };
    await updateTransaction(parseInt(id), updatedTransaction);
    router.back();
  };

  if (!transaction) {
    return <ThemedView><ThemedText>Loading...</ThemedText></ThemedView>;
  }

  return (
    <ThemedView style={styles.container}>
      <ScrollView>
        <ThemedText style={styles.label}>Date</ThemedText>
        <TextInput style={styles.input} value={date} onChangeText={setDate} />
        <ThemedText style={styles.label}>Account</ThemedText>
        <TextInput style={styles.input} value={account} onChangeText={setAccount} placeholder="e.g., Axis, RBL" />
        <ThemedText style={styles.label}>Type</ThemedText>
        <View style={styles.switchContainer}>
          <ThemedText>Debit</ThemedText>
          <Switch
            value={type === 'credit'}
            onValueChange={(value) => setType(value ? 'credit' : 'debit')}
          />
          <ThemedText>Credit</ThemedText>
        </View>
        <ThemedText style={styles.label}>Amount</ThemedText>
        <TextInput style={styles.input} value={amount} onChangeText={setAmount} keyboardType="numeric" placeholder="e.g., 100.00" />
        <ThemedText style={styles.label}>Description</ThemedText>
        <TextInput style={styles.input} value={description} onChangeText={setDescription} placeholder="e.g., Coffee with friends" />
        <ThemedText style={styles.label}>Category</ThemedText>
        <TextInput style={styles.input} value={category} onChangeText={setCategory} placeholder="e.g., Food, Travel" />
        <ThemedText style={styles.label}>For Whom</ThemedText>
        <TextInput style={styles.input} value={forWhom} onChangeText={setForWhom} placeholder="e.g., Self, Friends" />
        <ThemedText style={styles.label}>Balance</ThemedText>
        <TextInput style={styles.input} value={balance} onChangeText={setBalance} keyboardType="numeric" placeholder="e.g., 5000.00" />
        <View style={styles.switchContainer}>
            <ThemedText style={styles.label}>Is Closed Transaction?</ThemedText>
            <Switch value={isClosed} onValueChange={setIsClosed} />
        </View>
        <ThemedText style={styles.label}>Group ID</ThemedText>
        <TextInput style={styles.input} value={groupId} onChangeText={setGroupId} />
        <ThemedText style={styles.label}>UPI Type</ThemedText>
        <TextInput style={styles.input} value={upiType} onChangeText={setUpiType} />
        <ThemedText style={styles.label}>UPI Recipient</ThemedText>
        <TextInput style={styles.input} value={upiRecipient} onChangeText={setUpiRecipient} />
        <Button title="Update Transaction" onPress={handleUpdate} />
      </ScrollView>
    </ThemedView>
  );
}

const styles = StyleSheet.create({
    container: {
      flex: 1,
      padding: 20,
    },
    label: {
      fontSize: 16,
      marginVertical: 10,
    },
    input: {
      borderWidth: 1,
      borderColor: '#ccc',
      padding: 10,
      borderRadius: 5,
      backgroundColor: 'white',
    },
    switchContainer: {
      flexDirection: 'row',
      alignItems: 'center',
      justifyContent: 'space-between',
      marginVertical: 10,
    },
  });
