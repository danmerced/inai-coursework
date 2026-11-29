import java.math.BigDecimal;

public class EmployeeDemo {
    public static void main(String[] args) {
        Employee worker = new Employee("Alex", "Smith", new BigDecimal("45000"));
        System.out.println(worker);
        worker.setSalary(new BigDecimal("48500"));
        System.out.println("Updated salary: " + worker.getSalary());
        try {
            worker.setSalary(new BigDecimal("-500"));
        } catch (IllegalArgumentException e) {
            System.out.println("Rejected: " + e.getMessage());
        }
        System.out.println("Salary remains: " + worker.getSalary());
    }
}

class Employee {
    private String firstName;
    private String lastName;
    private BigDecimal salary;

    public Employee(String firstName, String lastName, BigDecimal salary) {
        setFirstName(firstName);
        setLastName(lastName);
        setSalary(salary);
    }

    private static String validateName(String value) {
        if (value == null || value.isBlank()) {
            throw new IllegalArgumentException("Name must not be empty");
        }
        return value.strip();
    }

    public String getFirstName() { return firstName; }
    public String getLastName() { return lastName; }
    public BigDecimal getSalary() { return salary; }
    public void setFirstName(String firstName) { this.firstName = validateName(firstName); }
    public void setLastName(String lastName) { this.lastName = validateName(lastName); }

    public void setSalary(BigDecimal salary) {
        if (salary == null || salary.signum() < 0) {
            throw new IllegalArgumentException("Salary must be non-negative");
        }
        this.salary = salary;
    }

    @Override
    public String toString() {
        return firstName + " " + lastName + ", salary: " + salary;
    }
}
