package com.civicsense.dao;

import java.util.List;
import java.util.Optional;

import javax.persistence.EntityManager;
import javax.persistence.EntityTransaction;

import com.civicsense.model.Employee;

public class EmployeeDAO {

    private final EntityManager em;

    public EmployeeDAO(EntityManager em) {
        this.em = em;
    }

    // ---------------------------------------------------------
    // Transaction helper
    // ---------------------------------------------------------

    private void runInTx(Runnable action) {

        EntityTransaction tx = em.getTransaction();

        boolean startedHere = !tx.isActive();

        try {

            if (startedHere) {
                tx.begin();
            }

            action.run();

            if (startedHere) {
                tx.commit();
            }

        } catch (Exception e) {

            if (startedHere && tx.isActive()) {
                tx.rollback();
            }

            throw new RuntimeException(
                    e.getMessage(),
                    e
            );
        }
    }

    // ---------------------------------------------------------
    // Save
    // ---------------------------------------------------------

    public void save(Employee e) {
        runInTx(() -> em.persist(e));
    }

    // ---------------------------------------------------------
    // Update
    // ---------------------------------------------------------

    public void update(Employee e) {
        runInTx(() -> em.merge(e));
    }

    // ---------------------------------------------------------
    // Find by ID
    // ---------------------------------------------------------

    public Optional<Employee> findById(Long id) {

        return Optional.ofNullable(
                em.createQuery(
                        "SELECT DISTINCT e " +
                        "FROM Employee e " +
                        "LEFT JOIN FETCH e.user " +
                        "LEFT JOIN FETCH e.department " +
                        "WHERE e.id = :id",
                        Employee.class
                )
                .setParameter("id", id)
                .getResultList()
                .stream()
                .findFirst()
                .orElse(null)
        );
    }

    // ---------------------------------------------------------
    // Find by User ID
    // ---------------------------------------------------------

    public Optional<Employee> findByUserId(Long userId) {

        return em.createQuery(
                "SELECT DISTINCT e " +
                "FROM Employee e " +
                "LEFT JOIN FETCH e.user " +
                "LEFT JOIN FETCH e.department " +
                "WHERE e.user.id = :uid",
                Employee.class
        )
        .setParameter("uid", userId)
        .getResultList()
        .stream()
        .findFirst();
    }

    // ---------------------------------------------------------
    // Find employees by Department
    // ---------------------------------------------------------

    public List<Employee> findByDept(Long deptId) {

        return em.createQuery(
                "SELECT DISTINCT e " +
                "FROM Employee e " +
                "LEFT JOIN FETCH e.user " +
                "LEFT JOIN FETCH e.department " +
                "WHERE e.department.id = :did " +
                "AND e.employeeStatus = com.civicsense.model.Employee.EmployeeStatus.ACTIVE",
                Employee.class
        )
        .setParameter("did", deptId)
        .getResultList();
    }

    // ---------------------------------------------------------
    // Find least loaded employee
    // ---------------------------------------------------------

    public Optional<Employee> findLeastLoadedInDept(Long deptId) {

        return em.createQuery(
                "SELECT e " +
                "FROM Employee e " +
                "LEFT JOIN FETCH e.user " +
                "LEFT JOIN FETCH e.department " +
                "WHERE e.department.id = :did " +
                "AND e.employeeStatus = com.civicsense.model.Employee.EmployeeStatus.ACTIVE " +
                "ORDER BY e.activeTaskCount ASC",
                Employee.class
        )
        .setParameter("did", deptId)
        .setMaxResults(1)
        .getResultList()
        .stream()
        .findFirst();
    }

    // ---------------------------------------------------------
    // Find ALL employees
    // ---------------------------------------------------------

    /**
     * IMPORTANT:
     * User and Department are LAZY relationships in Employee.
     *
     * The admin employees JSP accesses both relationships, so
     * fetch them in the same Hibernate query.
     */
    public List<Employee> findAll() {

        return em.createQuery(
                "SELECT DISTINCT e " +
                "FROM Employee e " +
                "LEFT JOIN FETCH e.user " +
                "LEFT JOIN FETCH e.department " +
                "ORDER BY e.totalResolved DESC",
                Employee.class
        )
        .getResultList();
    }

    // ---------------------------------------------------------
    // Top performers
    // ---------------------------------------------------------

    public List<Employee> getTopPerformers(int limit) {

        return em.createQuery(
                "SELECT DISTINCT e " +
                "FROM Employee e " +
                "LEFT JOIN FETCH e.user " +
                "LEFT JOIN FETCH e.department " +
                "WHERE e.employeeStatus = com.civicsense.model.Employee.EmployeeStatus.ACTIVE " +
                "ORDER BY e.totalResolved DESC",
                Employee.class
        )
        .setMaxResults(limit)
        .getResultList();
    }
}