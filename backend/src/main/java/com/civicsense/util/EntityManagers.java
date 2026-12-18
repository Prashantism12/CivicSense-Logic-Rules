package com.civicsense.util;

import java.lang.reflect.InvocationHandler;
import java.lang.reflect.InvocationTargetException;
import java.lang.reflect.Proxy;

import javax.persistence.EntityManager;
import javax.persistence.EntityManagerFactory;

/**
 * Gives every thread (= every HTTP request) its OWN EntityManager.
 *
 * The DAOs were written against a single shared EntityManager. A JPA EntityManager is NOT thread-safe, so
 * two users clicking at the same time (citizen + admin + employee) could corrupt each other's work.
 * {@link #proxy()} returns an EntityManager "facade" that the DAOs keep using unchanged; every call is routed
 * to the EntityManager that belongs to the current thread. {@link com.civicsense.filter.EntityManagerFilter}
 * closes it when the request ends.
 */
public final class EntityManagers {

    private static volatile EntityManagerFactory emf;
    private static final ThreadLocal<EntityManager> CURRENT = new ThreadLocal<>();
    private static EntityManager facade;

    private EntityManagers() {}

    public static void init(EntityManagerFactory factory) { emf = factory; }

    public static synchronized EntityManager proxy() {
        if (facade == null) {
            InvocationHandler h = (proxy, method, args) -> {
                if ("close".equals(method.getName()) && method.getParameterCount() == 0) return null; // owned by the filter
                try {
                    return method.invoke(current(), args);
                } catch (InvocationTargetException e) {
                    throw e.getCause();
                }
            };
            facade = (EntityManager) Proxy.newProxyInstance(EntityManagers.class.getClassLoader(),
                    new Class<?>[]{EntityManager.class}, h);
        }
        return facade;
    }

    private static EntityManager current() {
        EntityManager em = CURRENT.get();
        if (em == null || !em.isOpen()) {
            em = emf.createEntityManager();
            CURRENT.set(em);
        }
        return em;
    }

    /** Closes the current thread's EntityManager (rolls back anything left uncommitted). */
    public static void release() {
        EntityManager em = CURRENT.get();
        CURRENT.remove();
        if (em == null) return;
        try {
            if (em.isOpen() && em.getTransaction().isActive()) em.getTransaction().rollback();
        } catch (Exception ignored) { }
        try { if (em.isOpen()) em.close(); } catch (Exception ignored) { }
    }
}
