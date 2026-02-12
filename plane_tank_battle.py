#!/usr/bin/env python3
"""
飞机坦克大战游戏
- 玩家控制一架飞机，可以左右移动和发射子弹
- 屏幕下方有坦克敌人，会左右移动并向上发射子弹
- 目标是消灭所有坦克，同时避免被坦克的子弹击中
"""

import pygame
import sys
import random
import math

# 初始化pygame
pygame.init()

# 游戏常量
SCREEN_WIDTH = 800
SCREEN_HEIGHT = 600
FPS = 60

# 颜色定义
BLACK = (0, 0, 0)
WHITE = (255, 255, 255)
RED = (255, 0, 0)
GREEN = (0, 255, 0)
BLUE = (0, 120, 255)
YELLOW = (255, 255, 0)
ORANGE = (255, 165, 0)

class Player:
    """玩家飞机类"""
    def __init__(self):
        self.width = 40
        self.height = 30
        self.x = SCREEN_WIDTH // 2 - self.width // 2
        self.y = SCREEN_HEIGHT - 60
        self.speed = 5
        self.health = 100
        self.max_health = 100
        self.shoot_cooldown = 0
        self.cooldown_time = 15  # 射击冷却时间
        
    def update(self, keys):
        # 移动控制
        if keys[pygame.K_LEFT] or keys[pygame.K_a]:
            self.x = max(0, self.x - self.speed)
        if keys[pygame.K_RIGHT] or keys[pygame.K_d]:
            self.x = min(SCREEN_WIDTH - self.width, self.x + self.speed)
            
        # 射击冷却
        if self.shoot_cooldown > 0:
            self.shoot_cooldown -= 1
            
    def shoot(self):
        if self.shoot_cooldown <= 0:
            self.shoot_cooldown = self.cooldown_time
            return Bullet(self.x + self.width // 2 - 2, self.y, -8, BLUE)
        return None
        
    def draw(self, screen):
        # 绘制飞机主体
        points = [
            (self.x + self.width // 2, self.y),
            (self.x, self.y + self.height),
            (self.x + self.width, self.y + self.height)
        ]
        pygame.draw.polygon(screen, BLUE, points)
        
        # 绘制驾驶舱
        pygame.draw.circle(screen, WHITE, (self.x + self.width // 2, self.y + 10), 6)
        
        # 绘制生命条
        bar_width = 60
        bar_height = 8
        bar_x = self.x + self.width // 2 - bar_width // 2
        bar_y = self.y - 15
        
        pygame.draw.rect(screen, RED, (bar_x, bar_y, bar_width, bar_height))
        pygame.draw.rect(screen, GREEN, (bar_x, bar_y, bar_width * (self.health / self.max_health), bar_height))
        pygame.draw.rect(screen, WHITE, (bar_x, bar_y, bar_width, bar_height), 1)

class Tank:
    """坦克敌人类"""
    def __init__(self, x, y):
        self.width = 50
        self.height = 30
        self.x = x
        self.y = y
        self.speed = 2
        self.direction = 1  # 1向右，-1向左
        self.health = 50
        self.max_health = 50
        self.shoot_cooldown = random.randint(60, 120)  # 随机射击间隔
        self.color = RED
        
    def update(self):
        # 移动
        self.x += self.speed * self.direction
        
        # 边界检测
        if self.x <= 0 or self.x >= SCREEN_WIDTH - self.width:
            self.direction *= -1
            
        # 射击冷却
        if self.shoot_cooldown > 0:
            self.shoot_cooldown -= 1
            
    def shoot(self):
        if self.shoot_cooldown <= 0:
            self.shoot_cooldown = random.randint(90, 180)
            return Bullet(self.x + self.width // 2 - 2, self.y + self.height, 5, RED)
        return None
        
    def draw(self, screen):
        # 绘制坦克车身
        pygame.draw.rect(screen, self.color, (self.x, self.y + 10, self.width, 20))
        
        # 绘制坦克炮塔
        pygame.draw.rect(screen, ORANGE, (self.x + 15, self.y, 20, 15))
        
        # 绘制履带
        pygame.draw.rect(screen, (100, 100, 100), (self.x - 5, self.y + 25, self.width + 10, 8))
        
        # 绘制生命条
        bar_width = 40
        bar_height = 4
        bar_x = self.x + self.width // 2 - bar_width // 2
        bar_y = self.y - 8
        
        pygame.draw.rect(screen, RED, (bar_x, bar_y, bar_width, bar_height))
        pygame.draw.rect(screen, GREEN, (bar_x, bar_y, bar_width * (self.health / self.max_health), bar_height))
        pygame.draw.rect(screen, WHITE, (bar_x, bar_y, bar_width, bar_height), 1)

class Bullet:
    """子弹类"""
    def __init__(self, x, y, speed, color):
        self.x = x
        self.y = y
        self.speed = speed
        self.color = color
        self.radius = 4
        self.active = True
        
    def update(self):
        self.y += self.speed
        # 检查是否超出屏幕
        if self.y < 0 or self.y > SCREEN_HEIGHT:
            self.active = False
            
    def draw(self, screen):
        pygame.draw.circle(screen, self.color, (int(self.x), int(self.y)), self.radius)
        # 绘制子弹光晕
        pygame.draw.circle(screen, WHITE, (int(self.x), int(self.y)), self.radius - 2)

class Explosion:
    """爆炸效果类"""
    def __init__(self, x, y):
        self.x = x
        self.y = y
        self.radius = 5
        self.max_radius = 30
        self.growth_rate = 2
        self.active = True
        
    def update(self):
        self.radius += self.growth_rate
        if self.radius >= self.max_radius:
            self.active = False
            
    def draw(self, screen):
        # 绘制多层爆炸效果
        for i in range(3):
            alpha = 200 - i * 60
            radius = self.radius - i * 5
            if radius > 0:
                color = (255, 255 - i * 50, 0)
                pygame.draw.circle(screen, color, (int(self.x), int(self.y)), int(radius))

class Game:
    """主游戏类"""
    def __init__(self):
        self.screen = pygame.display.set_mode((SCREEN_WIDTH, SCREEN_HEIGHT))
        pygame.display.set_caption("飞机坦克大战")
        self.clock = pygame.time.Clock()
        self.font = pygame.font.Font(None, 36)
        self.small_font = pygame.font.Font(None, 24)
        
        # 游戏状态
        self.running = True
        self.game_state = "playing"  # playing, game_over, victory
        self.score = 0
        self.level = 1
        
        # 游戏对象
        self.player = Player()
        self.tanks = []
        self.bullets = []
        self.explosions = []
        
        # 创建初始坦克
        self.create_tanks()
        
    def create_tanks(self):
        """创建坦克"""
        self.tanks.clear()
        rows = 3
        cols = 8
        spacing_x = 80
        spacing_y = 60
        start_x = (SCREEN_WIDTH - (cols - 1) * spacing_x) // 2
        start_y = 80
        
        for row in range(rows):
            for col in range(cols):
                x = start_x + col * spacing_x
                y = start_y + row * spacing_y
                tank = Tank(x, y)
                # 不同行的坦克有不同的速度
                tank.speed = 1 + row * 0.5
                self.tanks.append(tank)
                
    def handle_events(self):
        """处理事件"""
        for event in pygame.event.get():
            if event.type == pygame.QUIT:
                self.running = False
            elif event.type == pygame.KEYDOWN:
                if event.key == pygame.K_SPACE:
                    bullet = self.player.shoot()
                    if bullet:
                        self.bullets.append(bullet)
                elif event.key == pygame.K_r and self.game_state != "playing":
                    self.restart_game()
                    
    def update(self):
        """更新游戏状态"""
        if self.game_state != "playing":
            return
            
        # 获取按键状态
        keys = pygame.key.get_pressed()
        
        # 更新玩家
        self.player.update(keys)
        
        # 更新坦克
        for tank in self.tanks[:]:
            tank.update()
            # 坦克随机射击
            bullet = tank.shoot()
            if bullet:
                self.bullets.append(bullet)
                
        # 更新子弹
        for bullet in self.bullets[:]:
            bullet.update()
            if not bullet.active:
                self.bullets.remove(bullet)
                
        # 更新爆炸效果
        for explosion in self.explosions[:]:
            explosion.update()
            if not explosion.active:
                self.explosions.remove(explosion)
                
        # 碰撞检测
        self.check_collisions()
        
        # 检查游戏结束条件
        self.check_game_over()
        
    def check_collisions(self):
        """碰撞检测"""
        # 玩家子弹 vs 坦克
        for bullet in self.bullets[:]:
            if bullet.speed < 0:  # 玩家子弹
                for tank in self.tanks[:]:
                    if (tank.x <= bullet.x <= tank.x + tank.width and
                        tank.y <= bullet.y <= tank.y + tank.height):
                        # 命中坦克
                        tank.health -= 25
                        bullet.active = False
                        self.explosions.append(Explosion(bullet.x, bullet.y))
                        if tank.health <= 0:
                            self.tanks.remove(tank)
                            self.score += 100
                        break
                        
        # 坦克子弹 vs 玩家
        for bullet in self.bullets[:]:
            if bullet.speed > 0:  # 坦克子弹
                if (self.player.x <= bullet.x <= self.player.x + self.player.width and
                    self.player.y <= bullet.y <= self.player.y + self.player.height):
                    # 命中玩家
                    self.player.health -= 10
                    bullet.active = False
                    self.explosions.append(Explosion(bullet.x, bullet.y))
                    if self.player.health <= 0:
                        self.game_state = "game_over"
                        
        # 清理无效子弹
        self.bullets = [bullet for bullet in self.bullets if bullet.active]
        
    def check_game_over(self):
        """检查游戏结束条件"""
        if len(self.tanks) == 0:
            self.game_state = "victory"
            
    def draw(self):
        """绘制游戏"""
        self.screen.fill(BLACK)
        
        # 绘制星空背景
        for i in range(50):
            x = random.randint(0, SCREEN_WIDTH)
            y = random.randint(0, SCREEN_HEIGHT)
            size = random.randint(1, 2)
            brightness = random.randint(100, 255)
            pygame.draw.circle(self.screen, (brightness, brightness, brightness), (x, y), size)
            
        # 绘制游戏对象
        self.player.draw(self.screen)
        
        for tank in self.tanks:
            tank.draw(self.screen)
            
        for bullet in self.bullets:
            bullet.draw(self.screen)
            
        for explosion in self.explosions:
            explosion.draw(self.screen)
            
        # 绘制UI
        self.draw_ui()
        
        # 绘制游戏结束/胜利界面
        if self.game_state != "playing":
            self.draw_game_over_screen()
            
        pygame.display.flip()
        
    def draw_ui(self):
        """绘制用户界面"""
        # 分数
        score_text = self.font.render(f"分数: {self.score}", True, WHITE)
        self.screen.blit(score_text, (10, 10))
        
        # 关卡
        level_text = self.font.render(f"关卡: {self.level}", True, WHITE)
        self.screen.blit(level_text, (10, 50))
        
        # 控制说明
        if self.game_state == "playing":
            controls = [
                "A/D 或 ←/→: 移动",
                "空格键: 射击",
                "R: 重新开始"
            ]
            for i, text in enumerate(controls):
                ctrl_text = self.small_font.render(text, True, YELLOW)
                self.screen.blit(ctrl_text, (SCREEN_WIDTH - 200, 10 + i * 25))
                
    def draw_game_over_screen(self):
        """绘制游戏结束界面"""
        overlay = pygame.Surface((SCREEN_WIDTH, SCREEN_HEIGHT), pygame.SRCALPHA)
        overlay.fill((0, 0, 0, 180))
        self.screen.blit(overlay, (0, 0))
        
        if self.game_state == "game_over":
            title = self.font.render("游戏结束!", True, RED)
        else:
            title = self.font.render("胜利!", True, GREEN)
            
        score_text = self.font.render(f"最终分数: {self.score}", True, WHITE)
        restart_text = self.font.render("按 R 键重新开始", True, YELLOW)
        
        self.screen.blit(title, (SCREEN_WIDTH // 2 - title.get_width() // 2, 200))
        self.screen.blit(score_text, (SCREEN_WIDTH // 2 - score_text.get_width() // 2, 250))
        self.screen.blit(restart_text, (SCREEN_WIDTH // 2 - restart_text.get_width() // 2, 300))
        
    def restart_game(self):
        """重新开始游戏"""
        self.player = Player()
        self.tanks.clear()
        self.bullets.clear()
        self.explosions.clear()
        self.score = 0
        self.level = 1
        self.game_state = "playing"
        self.create_tanks()
        
    def run(self):
        """运行游戏主循环"""
        while self.running:
            self.handle_events()
            self.update()
            self.draw()
            self.clock.tick(FPS)
            
        pygame.quit()
        sys.exit()

if __name__ == "__main__":
    # 检查pygame是否正确安装
    try:
        game = Game()
        print("飞机坦克大战游戏启动!")
        print("控制说明:")
        print("- A/D 或 左右方向键: 控制飞机移动")
        print("- 空格键: 发射子弹")
        print("- R键: 重新开始游戏")
        print("- ESC键或关闭窗口: 退出游戏")
        game.run()
    except ImportError:
        print("错误: 请先安装pygame库!")
        print("运行命令: pip install pygame")
    except Exception as e:
        print(f"游戏运行出错: {e}")