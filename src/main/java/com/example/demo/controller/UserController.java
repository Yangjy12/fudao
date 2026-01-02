package com.example.demo.controller;

import com.example.demo.dao.IUserDAO;
import com.example.demo.entity.User;
import com.github.pagehelper.PageHelper;
import com.github.pagehelper.PageInfo;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.validation.BindingResult;
import org.springframework.validation.annotation.Validated;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.multipart.MultipartFile;
import org.springframework.web.servlet.ModelAndView;
import org.springframework.web.servlet.mvc.support.RedirectAttributes;

import javax.servlet.http.HttpServletRequest;
import java.io.File;
import java.io.IOException;
import java.text.SimpleDateFormat;
import java.util.Date;
import java.util.ArrayList;
import java.util.List;
import java.util.Map;
import java.util.UUID;

@Controller
public class UserController {

	@Autowired
	private IUserDAO userDAO;

	// 处理根路径请求，重定向到用户列表页面
	@RequestMapping("/")
	public String index() {
		return "redirect:/list";
	}

	// 1. 日期格式化处理
	SimpleDateFormat formatter = new SimpleDateFormat("yyyy-MM-dd");

	// 分页查询用户列表
	@RequestMapping("/list")
	public String listUsers(
			@RequestParam(defaultValue = "1") int page,
			@RequestParam(defaultValue = "10") int size,
			@RequestParam(required = false) String name,
			@RequestParam(required = false) Integer age,
			Model model) throws Exception {

		// 设置分页参数
		PageHelper.startPage(page, size);
		
		// 使用多条件查询方法
		List<User> users = userDAO.searchByConditions(name, age);

		// 通过PageInfo获取分页信息，包括总记录数、总页数等
		PageInfo<User> pageInfo = new PageInfo<>(users);
		
		// 将数据传递到前端
		model.addAttribute("users", users);
		model.addAttribute("pageInfo", pageInfo);
		model.addAttribute("name", name);
		model.addAttribute("age", age);

		return "index";
	}

	// 编辑用户页面
	@RequestMapping("/edit/{id}")
	public String toEdit(@PathVariable("id") Integer id, @RequestParam(defaultValue = "10") int size, Model model) throws Exception {
		User user = userDAO.selectById(id);
		model.addAttribute("user", user);
		model.addAttribute("size", size);
		model.addAttribute("imagePath", user.getImagePath());
		return "edit";
	}

	// 4. 重定向示例
	@RequestMapping("/redirect")
	public String redirect() {
		return "redirect:/list"; // 重定向到 /list
	}

	// 搜索用户
	@RequestMapping("/search")
	public String searchUsers(@RequestParam(required = false) String name, Model model) throws Exception {
		List<User> users = userDAO.searchByName(name);
		model.addAttribute("users", users);
		model.addAttribute("name", name);
		return "index";
	}

	// 5. 批量删除用户
	@RequestMapping("/batchDelete")
	public String batchDelete(@RequestParam("ids") String[] ids, @RequestParam(defaultValue = "10") int size, RedirectAttributes redirectAttributes) throws Exception {
		for (String id : ids) {
			userDAO.deleteUser(Integer.parseInt(id));
		}
		redirectAttributes.addFlashAttribute("message", "批量删除成功");
		return "redirect:/list?size=" + size;
	}

	// 单个删除用户
	@RequestMapping("/delAction/{id}")
	public String deleteUser(@PathVariable("id") int id, @RequestParam(defaultValue = "10") int size, RedirectAttributes redirectAttributes) throws Exception {
		userDAO.deleteUser(id);
		redirectAttributes.addFlashAttribute("message", "删除成功");
		return "redirect:/list?size=" + size;
	}

	// 6. 图片上传处理方法
	@RequestMapping(value = "/uploadImage", method = RequestMethod.POST)
	@ResponseBody
	public String uploadImage(@RequestParam("image") MultipartFile image, HttpServletRequest request) throws IOException {
		if (image.isEmpty()) {
			return "error: Image is empty";
		}

		// 生成唯一文件名
		String originalFilename = image.getOriginalFilename();
		if (originalFilename == null || !isValidImageFile(originalFilename)) {
			return "error: Not a valid image file";
		}
		
		String extension = originalFilename.substring(originalFilename.lastIndexOf("."));
		String filename = UUID.randomUUID().toString() + extension;

		// 获取项目根目录下的images文件夹路径，确保图片保存在源码目录中
		String realPath = request.getServletContext().getRealPath("/images/");
		
		// 创建目录
		File saveDir = new File(realPath);
		if (!saveDir.exists()) {
			saveDir.mkdirs();
		}

		// 保存图片
		File destFile = new File(saveDir, filename);
		image.transferTo(destFile);
		System.out.println("File saved: " + destFile.getAbsolutePath()); // 调试信息
		// 检查文件是否实际存在
		System.out.println("File exists: " + destFile.exists()); // 调试信息
		// 返回图片路径（相对路径）
		return "/images/" + filename;
	}
	
	// 验证上传的文件是否为图片
	private boolean isValidImageFile(String filename) {
		String lowerCaseName = filename.toLowerCase();
		return lowerCaseName.endsWith(".jpg") || lowerCaseName.endsWith(".jpeg") || 
			   lowerCaseName.endsWith(".png") || lowerCaseName.endsWith(".gif") || 
			   lowerCaseName.endsWith(".bmp");
	}

	// 7. 数据校验 - 更新用户
	@RequestMapping(value = "/updateAction", method = RequestMethod.POST)
	public String updateAction(@Validated User user, BindingResult result, @RequestParam(value = "imageFile", required = false) MultipartFile imageFile, HttpServletRequest request, @RequestParam(defaultValue = "10") int size, RedirectAttributes redirectAttributes) throws Exception {
		if (result.hasErrors()) {
			// 有验证错误，返回编辑页面
			return "edit";
		}

		// 如果上传了新图片，则处理图片上传
		if (imageFile != null && !imageFile.isEmpty()) {
			// 获取文件名
			String fileName = imageFile.getOriginalFilename();
			if (fileName != null && isValidImageFile(fileName)) {
				// 获取文件后缀
				String suffix = fileName.substring(fileName.lastIndexOf("."));
				// 生成唯一文件名
				String newFileName = UUID.randomUUID().toString() + suffix;
				
				// 获取保存路径
				String savePath = request.getServletContext().getRealPath("/images/");
				
				// 创建目录
				File dir = new File(savePath);
				if (!dir.exists()) {
					dir.mkdirs();
				}
				// 保存文件
				File saveFile = new File(dir, newFileName);
				imageFile.transferTo(saveFile);
				// 设置用户的新图片路径
				user.setImagePath("/images/" + newFileName);
			} else {
				// 如果不是有效图片文件，可以跳过上传或记录日志
				System.out.println("Invalid image file: " + fileName);
			}
		}

		System.out.println("Updating user with imagePath: " + user.getImagePath());
		userDAO.updateUser(user);
		redirectAttributes.addFlashAttribute("message", "更新成功");
		return "redirect:/list?size=" + size;
	}

	// 7. 批量修改用户状态（示例）
	@RequestMapping("/batchUpdate")
	public String batchUpdate(@RequestParam("ids") String[] ids, @RequestParam(defaultValue = "10") int size, RedirectAttributes redirectAttributes) throws Exception {
		// 示例：批量修改用户性别
		for (String id : ids) {
			User user = userDAO.selectById(Integer.parseInt(id));
			if (user != null) {
				user.setSex(user.getSex().equals("男") ? "女" : "男");
				userDAO.updateUser(user);
			}
		}
		redirectAttributes.addFlashAttribute("message", "批量更新成功");
		return "redirect:/list?size=" + size;
	}

	// 8. 级联查询示例（模拟）
	@RequestMapping("/userDetail/{id}")
	public String userDetail(@PathVariable("id") int id, @RequestParam(defaultValue = "10") int size, Model model) throws Exception {
		User user = userDAO.selectById(id);
		model.addAttribute("user", user);
		// 模拟级联查询，实际应在DAO层实现
		model.addAttribute("userOrders", new ArrayList<>()); // 模拟用户订单
		model.addAttribute("size", size);
		return "userDetail";
	}

	// 9. 数据类型转换示例
	@RequestMapping("/convertDate")
	@ResponseBody
	public String convertDate(@RequestParam("dateStr") Date date) {
		// Spring会自动转换日期字符串为Date对象
		return "转换后的日期: " + formatter.format(date);
	}

	// 10. 异常处理示例
	@ExceptionHandler(Exception.class)
	public ModelAndView handleException(Exception e) {
		ModelAndView modelAndView = new ModelAndView("error");
		modelAndView.addObject("error", e.getMessage());
		return modelAndView;
	}

	// 11. 批量插入示例
	@RequestMapping("/batchInsert")
	public String batchInsert(@RequestParam(defaultValue = "10") int size, RedirectAttributes redirectAttributes) throws Exception {
		List<User> users = new ArrayList<>();
		// 创建测试数据
		for (int i = 0; i < 5; i++) {
			User user = new User();
			user.setName("测试用户" + i);
			user.setAge(20 + i);
			user.setSex(i % 2 == 0 ? "男" : "女");
			// 创建测试日期
			Date currentDate = new Date();
			java.util.Calendar calendar = java.util.Calendar.getInstance();
			calendar.setTime(currentDate);
			calendar.add(java.util.Calendar.YEAR, -i);
			user.setBirthDate(calendar.getTime());
			users.add(user);
		}
		userDAO.batchInsert(users);
		redirectAttributes.addFlashAttribute("message", "批量插入成功");
		return "redirect:/list?size=" + size;
	}

	// 12. 处理get请求参数的封装
	@RequestMapping("/getParams")
	public String getParams(User user, Model model) {
		// Spring会自动封装请求参数到User对象
		model.addAttribute("user", user);
		return "params";
	}

	// 13. 查询字符串参数处理
	@RequestMapping("/queryString")
	public String queryString(@RequestParam Map<String, String> params, Model model) {
		model.addAttribute("params", params);
		return "queryString";
	}

	// 14. 路径传递多个参数示例
	@RequestMapping("/user/search/{name}/{age}")
	public String searchByPathParams(@PathVariable("name") String name, @PathVariable("age") Integer age, Model model) throws Exception {
		// 使用路径参数调用多条件查询方法
		List<User> users = userDAO.searchByConditions(name, age);
		model.addAttribute("users", users);
		model.addAttribute("name", name);
		model.addAttribute("age", age);
		return "index";
	}

	// 15. 路径参数与查询参数混合使用示例
	@RequestMapping("/user/search/{name}")
	public String searchByMixedParams(@PathVariable("name") String name, @RequestParam(required = false) Integer age, @RequestParam(defaultValue = "1") int page, @RequestParam(defaultValue = "10") int size, Model model) throws Exception {
		// 设置分页参数
		PageHelper.startPage(page, size);
		// 使用混合参数调用多条件查询方法
		List<User> users = userDAO.searchByConditions(name, age);
		PageInfo<User> pageInfo = new PageInfo<>(users);
		// 将数据传递到前端
		model.addAttribute("users", users);
		model.addAttribute("pageInfo", pageInfo);
		model.addAttribute("name", name);
		model.addAttribute("age", age);
		return "index";
	}
}