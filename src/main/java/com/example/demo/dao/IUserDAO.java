package com.example.demo.dao;

import java.util.List;

import com.example.demo.entity.User;
import org.apache.ibatis.annotations.*;
import org.springframework.stereotype.Repository;

@Repository
public interface IUserDAO {
	@Select("select * from user")
	public List<User> selectAll() throws Exception;

	@Insert("insert into user(id,name,age,sex,birth_date,image_path) values (default,#{name},#{age},#{sex},#{birthDate},#{imagePath})")
	public void insertUser(User user)throws Exception;

	@Select("select * from user where id=#{id}")
	public User selectById(int id)throws Exception;

	@Update("update user set name=#{name}, age=#{age}, sex=#{sex}, birth_date=#{birthDate}, image_path=#{imagePath} where id=#{id}")
	public void updateUser(User user)throws Exception;

	@Delete("delete from user where id=#{id}")
	public void deleteUser(int id)throws Exception;

	@Select("SELECT * FROM user WHERE name LIKE CONCAT('%', #{name}, '%')")
	List<User> searchByName(@Param("name") String name);
	
	// 多条件查询用户，SQL语句在UserMapper.xml中定义
	List<User> searchByConditions(@Param("name") String name, @Param("age") Integer age);

	@Select("SELECT * FROM user WHERE id IN (${ids})")
	List<User> selectByIds(@Param("ids") String ids);

	@Insert("<script>INSERT INTO user(name, age, sex, birth_date) VALUES " +
			"<foreach collection='users' item='user' separator=','>" +
			"(#{user.name}, #{user.age}, #{user.sex}, #{user.birthDate})" +
			"</foreach></script>")
	public void batchInsert(@Param("users") List<User> users)throws Exception;

}