public class AccountQueryAction {
  @InvocableMethod(label='Get Account Names' description='Returns the list of account names corresponding to the specified account IDs.' category='Account')
  public static List<List<String>> getAccountNames() {
    List<List<String>> wrapper = new List<List<String>>();
    List<Account> accounts = [SELECT Name FROM Account Limit 1];

    List<String> accountNames;
    for (Account account : accounts) {
      accountNames = new List<String>();
      accountNames.add(account.Name);
       wrapper.add(accountNames);
    }
    return wrapper;
  }
}