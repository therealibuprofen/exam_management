package us.sep.biz.user.service;


import org.springframework.security.core.userdetails.UserDetails;
import org.springframework.security.core.userdetails.UserDetailsService;
import org.springframework.stereotype.Service;
import us.sep.biz.user.JwtUser;
import us.sep.user.entity.User;


/**
 * @description UserDetailsService实现类
 */
@Service
public class UserDetailsServiceImpl implements UserDetailsService {

    private final UserService userService;

    public UserDetailsServiceImpl(UserService userService) {
        this.userService = userService;
    }

    @Override
    public UserDetails loadUserByUsername(String name) {
        System.out.println("加载用户: " + name);
        User user = userService.find(name);
        System.out.println("找到用户: " + user.getUserName() + ", 启用状态: " + user.getEnabled());
        System.out.println("用户角色数量: " + (user.getUserRoles() != null ? user.getUserRoles().size() : 0));
        if (user.getUserRoles() != null && !user.getUserRoles().isEmpty()) {
            user.getUserRoles().forEach(ur -> System.out.println("  - 角色: " + ur.getRole().getName()));
        }
        JwtUser jwtUser = new JwtUser(user);
        System.out.println("JwtUser 权限数量: " + jwtUser.getAuthorities().size());
        return jwtUser;
    }

}
