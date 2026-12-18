package com.civicsense.filter;

import java.io.IOException;

import javax.servlet.Filter;
import javax.servlet.FilterChain;
import javax.servlet.ServletException;
import javax.servlet.ServletRequest;
import javax.servlet.ServletResponse;

import com.civicsense.util.EntityManagers;

/** Closes the per-request EntityManager once the response (including JSP rendering) is finished. */
public class EntityManagerFilter implements Filter {
    @Override
    public void doFilter(ServletRequest req, ServletResponse resp, FilterChain chain) throws IOException, ServletException {
        try {
            chain.doFilter(req, resp);
        } finally {
            EntityManagers.release();
        }
    }
}
