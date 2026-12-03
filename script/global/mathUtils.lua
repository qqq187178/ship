-- math计算相关处理函数

-- 检测rect1是否完全包含rect2
function Math_checkContainsRect(rect1, rect2)
	local isCon=false
	local x1=rect1.origin.x
	local y1=rect1.origin.y
	local x11=x1+rect1.size.width
	local y11=y1+rect1.size.height

	local x2=rect2.origin.x
	local y2=rect2.origin.y
	local x22=x2+rect2.size.width
	local y22=y2+rect2.size.height

	print("x1...", x1, y1, x11, y11,   x2, y2, x22, y22)
	print(x2>=x1 , x22<=x11 , y2>=y1 , y22<=y11)
	if x2>=x1 and x22<=x11 and y2>=y1 and y22<=y11 then
		return true
	else
		return false
	end
end

-- 检测rect1是否完全包含x2, y2
function Math_checkContainsPoint_scale(rect1, x2, y2, scale)
	local w1=rect1.size.width
	local h1=rect1.size.height
	local ax1=(w1-w1*scale)*0.5
	local ay1=(h1-h1*scale)*0.5
	local x1=rect1.origin.x+ax1
	local y1=rect1.origin.y+ay1
	local x11=x1+w1*scale
	local y11=y1+h1*scale

	if x2>x1 and x2<x11 and y2>y1 and y2<y11 then
		return true
	else
		return false
	end
end

-- 检测rect1是否完全包含x2, y2
function Math_checkContainsPoint(rect1, x2, y2)
    local x1=rect1.origin.x
    local y1=rect1.origin.y
    local x11=x1+rect1.size.width
    local y11=y1+rect1.size.height

    if x2>x1 and x2<x11 and y2>y1 and y2<y11 then
        return true
    else
        return false
    end
end

-- 检测rect1是否完全包含x2, y2
function Math_checkContainsPoint2(x1,y1,x11,y11, x2, y2)
    if x2>x1 and x2<x11 and y2>y1 and y2<y11 then
        return true
    else
        return false
    end
end

-- 检测rect1与rect2是否相交，边框挨着不算相交
function Math_checkIntersectsRect(rect1, rect2)
	if rect1:intersectsRect(rect2)==true then
		local x=rect1.origin.x+1
		local y=rect1.origin.y+1
		local w=rect1.size.width-2
		local h=rect1.size.height-2
		local newRect=CCRect(x, y, w, h)
		if newRect:intersectsRect(rect2)==true then
			return true
		end
	end
	return false
end

function P_rect(rect)
	local x=rect.origin.x
	local y=rect.origin.y
	local w=rect.size.width
	local h=rect.size.height
	print("rect.....", x, y, w, h)
end

-- 四舍五入，n=1是四舍五入到整数
function G_roundOff(num, n)
    if n==nil then
        n=1
    end
    if n > 0 then
        local scale = math.pow(10, n-1)
        return math.floor(num / scale + 0.5) * scale
    elseif n < 0 then
        local scale = math.pow(10, n)
        return math.floor(num / scale + 0.5) * scale
    elseif n == 0 then
        return num
    end
end
function G_countDigit( nums)--计算位数
    if nums==0 then
        return tostring(0)
    end
    local numsStr = ""
    while(nums>0) do 
        if nums < 1000 then
            numsStr =nums..numsStr
            nums = 0
        else

            local lastNums = math.mod(nums,1000)
            if lastNums >=0 then
                if lastNums<10 then
                    lastNums ="00"..lastNums
                elseif lastNums<100 then
                    lastNums ="0"..lastNums
                end
                numsStr =","..lastNums..numsStr           
            end
            nums = math.floor(nums/1000)
            
        end
    end
    return numsStr
end

--------按mid获取座标点
function G_getPosByMid(mid)
    if mid and mid<=360000 and mid>=1 then
        local x = mid % 600
        if x == 0 then  x = 600 end
        local y = math.ceil(mid /600)
        return {x=x,y=y}
    end
end

function G_getMidByPos(x,y)
	if x and y then
	    local mid = (y-1)*600 + x
	    if mid < 1 or mid > 360000 then
	    else
	    	return mid
	    end
	end
end

function G_dec2Bin(dec)
	if dec==nil then
		dec=0
	end
    local temp = {}
    local result = {}
    while (dec>0) do
        quo = dec % 2
        dec = math.floor(dec / 2)
        table.insert(temp,quo)
    end
    return temp
end

function G_getDFProNum(curNum, maxNum, numTb)
	local midNum=maxNum/(#numTb-1)
	local curPro=0
	for k,v in pairs(numTb) do
		local keNum=numTb[k]
		if curNum>=keNum then
			curPro = curPro + midNum
		else
			local preNum=numTb[k-1] or 0
			curPro = curPro + (curNum-preNum)/(keNum-preNum)*midNum
			print(curNum, preNum, keNum, midNum, (curNum-preNum)/(keNum-preNum)*midNum)
			return math.max(0, curPro-midNum)
		end
	end
	return math.max(0, curPro-midNum)
end

-- 获取两点之间的夹角，按竖线处理
function getR(stPos, endPos)
	local x1,y1=stPos.x,stPos.y
    local x2,y2=endPos.x,endPos.y
    local rotation=90-math.atan2(y2-y1,x2-x1)*180/math.pi
    local disNum=math.sqrt(math.pow((y2-y1),2)+math.pow((x2-x1),2))
    return rotation, disNum
end

-- 获取一个数字 整数部分的长度（兼容科学计数法）
-- getZeroNum: 获取0的个数  比如：1500中有3个0
function G_getNumberLength(num, getZeroNum)
	local len = 0
    local tmp = num
    if getZeroNum == true then
    	tmp = tmp / 10
    end
    while (tmp >= 1) do
        len = len + 1
        tmp = tmp / 10
    end
    return len
end
-- 两点之间距离
function G_getDistance(x1,y1,x2,y2)
    return math.sqrt(math.pow((y2-y1),2)+math.pow((x2-x1),2))
end

-- 判断一个点是否在椭圆内
function G_inOval(x1, y1, x2, y2, a, b)
	local num=math.pow((x1-x2),2)/math.pow(a,2)+math.pow((y1-y2),2)/math.pow(b,2)
	return num<1
end

-- 根据速度计算两点间移动到哪
function G_moveXY(sx, sy, tx, ty, moveDis)
	local x1,y1,x2,y2=sx, sy, tx, ty
	local r=math.atan2(y2-y1,x2-x1)*180/math.pi
	local disNum=math.sqrt(math.pow((y2-y1),2)+math.pow((x2-x1),2))
	local r1=math.sin(math.rad(r))--y弧度
    local r2=math.cos(math.rad(r))--x
    local mx=x1+moveDis*r2
    local my=y1+moveDis*r1

    return mx,my,r
end

function G_moveXY5(x1,y1,x2,y2, moveDis)
    local r=math.atan2(y2-y1,x2-x1)
    local mx=moveDis*math.cos(r)--x
    local my=moveDis*math.sin(r)--y弧度

    return x1+mx,y1+my,r,mx,my
end

-- 根据起始点，角度，距离，获得目标点
function G_moveXY2(sx, sy, r, dis)
    local radian = r * 3.1416 /180
    local ax = dis * math.cos(radian)
    local ay = dis * math.sin(radian)
    local x = sx + ax
    local y = sy + ay
    return x, y, ax, ay
end

function G_moveXY4(x1,y1,x2,y2, moveDis)
    local x,y,r,mx,my=G_moveXY5(x1,y1,x2,y2, moveDis)
    return x,y,r*180/3.14,mx,my
end

-- 根据速度计算两点间移动到哪,如果进入结界，重置为结界边缘
function G_moveXY3(x1, y1, x2, y2, moveDis, minDis, curDis)
    local curDis=curDis or G_getDistance(x1,y1,x2,y2)
    local isCross=false
    if curDis-moveDis<minDis then
        moveDis=curDis-minDis
        isCross=true
    end

    local X=x2-x1
    local Y=y2-y1
    local x=moveDis/curDis*X+x1
    local y=moveDis/curDis*Y+y1

    return x, y, isCross, curDis
end


-- 算两个点之间的夹角
function G_getAngleByPos(p1, p2)
	local p = {}  
	p.x = p2.x - p1.x  
	p.y = p2.y - p1.y  

	local r = math.atan2(p.y,p.x)*180/math.pi  
	-- print("夹角[-180 ~ 180]:",r)  
	return r  
end

-- 随机获取n个[x, y]区间内的随机数
function G_getRandomNumTb(x, y, n)
	local tb = {}
	for i=x, y, 1 do
		table.insert(tb, i)
	end
	local length = math.abs(y-x)+1
	for i = 1, n, 1 do
		local ri = math.random(i, length) -- 先随机出来一个下标，把随机出来的下标对应的值和table[i]对应的值交换位置，table的前n个值就是需要的结果
		local tmp = tb[i]
		tb[i] = tb[ri]
		tb[ri] = tmp
	end

	local retTb = {}
	for i = 1, n, 1 do
		table.insert(retTb, tb[i])
	end
	return retTb
end

-- 判断点 (px, py) 是否在四边形内
function G_isPointInPolygon(px, py, polygon)
    local n = #polygon
    local inside = false
    local x1, y1, x2, y2

    for i = 1, n do
        -- 获取四边形的每一条边
        x1, y1 = polygon[i][1], polygon[i][2]
        x2, y2 = polygon[(i % n) + 1][1], polygon[(i % n) + 1][2]

        -- 判断点是否在边的左侧
        if py > math.min(y1, y2) then
            if py <= math.max(y1, y2) then
                if px <= math.max(x1, x2) then
                    if y1 ~= y2 then
                        xinters = (py - y1) * (x2 - x1) / (y2 - y1) + x1
                    end
                    if x1 == x2 or px <= xinters then
                        inside = not inside
                    end
                end
            end
        end
    end

    return inside
end

-- 检测线段与圆是否相交
function G_segment_circle_intersection(sx1, sy1, sx2, sy2, cx, cy, radius)
    -- 计算线段方向向量
    local dx = sx2 - sx1
    local dy = sy2 - sy1
    
    -- 计算线段长度的平方
    local length_squared = dx * dx + dy * dy
    
    -- 如果线段长度为0，检查点是否在圆内
    if length_squared == 0 then
        local distance_squared = (sx1 - cx)^2 + (sy1 - cy)^2
        return distance_squared <= radius * radius
    end
    
    -- 计算从线段起点到圆心的向量
    local ox = cx - sx1
    local oy = cy - sy1
    
    -- 计算投影参数t (线段起点到最近点的比例)
    local t = (ox * dx + oy * dy) / length_squared
    
    -- 将t限制在[0,1]范围内，确保点在线段上
    t = math.max(0, math.min(1, t))
    
    -- 计算线段上离圆心最近的点
    local closest_x = sx1 + t * dx
    local closest_y = sy1 + t * dy
    
    -- 计算最近点到圆心的距离平方
    local distance_squared = (closest_x - cx)^2 + (closest_y - cy)^2
    
    -- 判断是否相交：距离平方 <= 半径平方
    return distance_squared <= radius * radius
end

-- 计算线段两侧平行线的端点坐标
function G_calculateParallelLines(x1, y1, x2, y2, dis)
    -- 计算线段向量
    local dx = x2 - x1
    local dy = y2 - y1
    
    -- 计算线段长度
    local length = math.sqrt(dx * dx + dy * dy)
    
    -- 检查线段长度是否为0
    if length == 0 then
        error("线段长度不能为0")
    end
    
    -- 计算单位法向量（垂直于线段方向的单位向量）
    local nx = -dy / length
    local ny = dx / length
    
    -- 计算左侧平行线的端点
    local left_x1 = x1 + nx * dis
    local left_y1 = y1 + ny * dis
    local left_x2 = x2 + nx * dis
    local left_y2 = y2 + ny * dis
    
    -- 计算右侧平行线的端点
    local right_x1 = x1 - nx * dis
    local right_y1 = y1 - ny * dis
    local right_x2 = x2 - nx * dis
    local right_y2 = y2 - ny * dis
    
    -- 返回两条平行线的端点坐标
    return {
            {left_x1, left_y1, left_x2, left_y2},
            {right_x1, right_y1, right_x2, right_y2}
        }
end


function G_find_intersection_with_rectangle(sx, sy, angle, x1, y1, x2, y2)
    local rad = math.rad(angle)  -- 将角度转为弧度
    local dx = math.cos(rad)     -- 单位方向向量的 x 分量
    local dy = math.sin(rad)     -- 单位方向向量的 y 分量

    -- 初始化最短交点和距离
    local intersection_x, intersection_y = nil, nil
    local min_distance = math.huge

    -- 定义矩形的4条边 (x固定或y固定)
    local edges = {
        {x1, y1, x1, y2}, -- 左边界
        {x2, y1, x2, y2}, -- 右边界
        {x1, y1, x2, y1}, -- 下边界
        {x1, y2, x2, y2}  -- 上边界
    }

    -- 检查每条边是否有交点
    for _, edge in ipairs(edges) do
        local ex1, ey1, ex2, ey2 = unpack(edge)
        local ix, iy = nil, nil

        if ex1 == ex2 then
            -- 边是垂直线：x = ex1，求 y
            local x = ex1
            local t = (x - sx) / dx
            if t >= 0 then
                local y = sy + t * dy
                if y >= ey1 and y <= ey2 then
                    ix, iy = x, y
                end
            end
        elseif ey1 == ey2 then
            -- 边是水平线：y = ey1，求 x
            local y = ey1
            local t = (y - sy) / dy
            if t >= 0 then
                local x = sx + t * dx
                if x >= ex1 and x <= ex2 then
                    ix, iy = x, y
                end
            end
        end

        -- 如果有交点，计算到起点的距离并更新最近交点
        if ix and iy then
            local distance = math.sqrt((ix - sx)^2 + (iy - sy)^2)
            if distance < min_distance then
                min_distance = distance
                intersection_x, intersection_y = ix, iy
            end
        end
    end

    return intersection_x, intersection_y
end

-- 旋转点
function G_rotate_point(x1, y1, x2, y2, r)
    -- 计算从圆心到点的角度
    local angle = math.atan2(y2 - y1, x2 - x1)
    
    -- 顺时针旋转 r 度（转为弧度）
    local angle_rad = math.rad(r)
    local new_angle = angle - angle_rad  -- 顺时针旋转时，减去角度

    -- 计算旋转后的点坐标
    local radius = math.sqrt((x2 - x1)^2 + (y2 - y1)^2)  -- 圆的半径
    local x_new = x1 + radius * math.cos(new_angle)
    local y_new = y1 + radius * math.sin(new_angle)

    return x_new, y_new
end


-- 求解两条直线的交点
function G_line_intersection(x1, y1, x2, y2, x3, y3, x4, y4)
    -- 计算直线1的系数 A1, B1, C1
    local A1 = y2 - y1
    local B1 = x1 - x2
    local C1 = x2 * y1 - x1 * y2

    -- 计算直线2的系数 A2, B2, C2
    local A2 = y4 - y3
    local B2 = x3 - x4
    local C2 = x4 * y3 - x3 * y4

    -- 计算行列式的分母
    local denominator = A1 * B2 - A2 * B1

    if denominator == 0 then
        return nil  -- 两条直线平行或重合
    end

    -- 计算交点的 x 和 y 坐标
    local x = (B1 * C2 - B2 * C1) / denominator
    local y = (A2 * C1 - A1 * C2) / denominator

    return x, y
end

-- 计算两点的中间点
function G_midpoint(x1, y1, x2, y2)
    local xm = (x1 + x2) / 2
    local ym = (y1 + y2) / 2
    return xm, ym
end


-- Fisher-Yates 洗牌算法
function G_shuffleArray(array)
    local n = #array  -- 获取数组长度
    for i = n, 2, -1 do
        -- 生成随机索引
        local j = math.random(1, i)
        -- 交换元素
        array[i], array[j] = array[j], array[i]
    end
    return array
end

-- 根据鼠标点获取摇杆内圈的位置
function G_getRoyjockPos(mx, my, jx, jy, r, R)
    local X=mx-jx
    local Y=my-jy

    local x=r/R*X
    local y=r/R*Y

    return jx+x, jy+y
end

-- 判断两个圆是否相交捡漏版，能过滤掉两个圆半径之和范围外的物体
function G_circleHit_easy(x1,y1,x2,y2,r1,r2)
    local r3=r1+r2
    local noHitX=x1-x2>0 and (x1-x2>r3) or (x2-x1>r3)
    local noHitY=y1-y2>0 and (y1-y2>r3) or (y2-y1>r3)
    if noHitX==true or noHitY==true then
        return false
    end
    return true
end

-- 判断两个圆是否相交
-- sqrt这种开方运算的效率远比平方低的多。求(r1+r2)^2 和distance^2进行比较，提高运行效率
function G_circleHit(x1,y1,x2,y2,r1,r2)
    -- 先粗略过滤下相交
    if G_circleHit_easy(x1,y1,x2,y2,r1,r2)==true then
        local dis=math.pow((y2-y1),2)+math.pow((x2-x1),2)
        return dis<=math.pow((r1+r2), 2), math.sqrt(dis)
    end
    return false
end

function getR2(stPos, endPos)
    local x1,y1=stPos.x,stPos.y
    local x2,y2=endPos.x,endPos.y
    local rotation=math.atan2(y2-y1,x2-x1)*180/math.pi
    return rotation
end

function G_getInt(num)
    return num
    -- return math.floor(num*10 + 0.5)/10
end

function G_hide(sp)
    sp:setPosition(9999,9999)
    sp:setVisible(false)
end

function G_remove(sp)
    sp:removeFromParentAndCleanup(true)
    sp=nil
end

-- 检测一个点是否在屏幕内, addNum差值，比如子弹是否在屏幕内，差值是子弹宽高
function Math_outScrenByPoint(x1, y1, addNum)
    addNum=addNum or 0
    local lx=-1*addNum
    local rx=G_SW+addNum
    local ty=G_SH+addNum
    local by=-1*addNum

    if x1<lx or x1>rx or y1<by or y1>ty then
        return true
    else
        return false
    end
end

-- 两点之间距离平方
function G_getDistance2(x1,y1,x2,y2)
    return math.pow((y2-y1),2)+math.pow((x2-x1),2)
end

-- 判断两点距离是否小于某个值，这里没有开放，效率会高一些
function G_getDistance3(x1,y1,x2,y2,dis)
    return math.pow((y2-y1),2)+math.pow((x2-x1),2)<math.pow(dis, 2)
end

-- 点(x,y)是否再rect里
function M_inRect(lx,rx,by,ty,x,y)
    if x>lx and x<rx and y>by and y<ty then
        return true
    else
        return false
    end
end

function M_getTuoyuanX(a, t)
    return -a*cos(2*3.1415926*t)+a; 
end

function M_getTuoyuanY(b, t)
    return b*sin(2*3.1415926*t)
end

-- 圆形与矩形碰撞检测函数
-- rect: 矩形对象，包含x, y, width, height属性
-- circle: 圆形对象，包含x, y, radius属性
function G_circleRectCollision(rect, circle)
    -- 找出矩形上离圆心最近的点
    local closestX = math.max(rect.x, math.min(circle.x, rect.x + rect.width))
    local closestY = math.max(rect.y, math.min(circle.y, rect.y + rect.height))
    
    -- 计算最近点与圆心的距离
    local distanceX = circle.x - closestX
    local distanceY = circle.y - closestY
    local distanceSquared = distanceX * distanceX + distanceY * distanceY
    
    -- 判断距离是否小于等于圆半径
    return distanceSquared <= (circle.radius * circle.radius)
end


-- 辅助函数: 判断两条线段是否相交
function G_linesIntersect(line1, line2)
    local function cross(x1, y1, x2, y2)
        return x1 * y2 - x2 * y1
    end
    
    local r_x = line1.x2 - line1.x1
    local r_y = line1.y2 - line1.y1
    local s_x = line2.x2 - line2.x1
    local s_y = line2.y2 - line2.y1
    
    local cross_rs = cross(r_x, r_y, s_x, s_y)
    local q_minus_p_x = line2.x1 - line1.x1
    local q_minus_p_y = line2.y1 - line1.y1
    
    if math.abs(cross_rs) < 1e-10 then
        return false -- 平行线段
    end
    
    local t = cross(q_minus_p_x, q_minus_p_y, s_x, s_y) / cross_rs
    local u = cross(q_minus_p_x, q_minus_p_y, r_x, r_y) / cross_rs
    
    return t >= 0 and t <= 1 and u >= 0 and u <= 1
end