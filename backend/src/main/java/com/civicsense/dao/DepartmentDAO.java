package com.civicsense.dao;

import com.civicsense.model.Department;
import javax.persistence.EntityManager;
import javax.persistence.EntityTransaction;
import java.util.List;
import java.util.Optional;

public class DepartmentDAO {
    private final EntityManager em;
    public DepartmentDAO(EntityManager em) { this.em = em; }

    private void runInTx(Runnable action) {
        EntityTransaction tx = em.getTransaction();
        boolean startedHere = !tx.isActive();
        try {
            if (startedHere) tx.begin();
            action.run();
            if (startedHere) tx.commit();
        } catch (Exception e) {
            if (startedHere && tx.isActive()) tx.rollback();
            throw new RuntimeException(e.getMessage(), e);
        }
    }

    public void save(Department d)   { runInTx(() -> em.persist(d)); }
    public void update(Department d) { runInTx(() -> em.merge(d)); }

    public Optional<Department> findById(Long id) {
        return Optional.ofNullable(em.find(Department.class, id));
    }

    public Optional<Department> findByCode(String code) {
        return em.createQuery("SELECT d FROM Department d WHERE d.code = :c", Department.class)
            .setParameter("c", code).getResultList().stream().findFirst();
    }

    public List<Department> findAll() {
        return em.createQuery("SELECT d FROM Department d WHERE d.isActive = TRUE ORDER BY d.name", Department.class)
            .getResultList();
    }
}
