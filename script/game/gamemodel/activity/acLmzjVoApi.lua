acLmzjVoApi={}

function acLmzjVoApi:getAcVo()
	return activityVoApi:getActivityVo("lmzj")
end

function acLmzjVoApi:updateData(data)
	local vo = self:getAcVo()
	vo:updateData(data)
	activityVoApi:updateShowState(vo)
end

function acLmzjVoApi:getCfg(key)
	local vo = self:getAcVo()
	if key ~= nil then
		return vo.acCfg[key]
	else
		return vo.acCfg
	end
end

function acLmzjVoApi:acIsStop()
	local vo=self:getAcVo()
	if vo and base.serverTime<vo.et then
		return false
	end
	return true
end

function acLmzjVoApi:canReward()
	local vo=self:getAcVo()
	local cfg=self:getCfg()
	
	return acLmzjVoApi:canReward_task()
end

function acLmzjVoApi:canReward_task()
	local vo = acLmzjVoApi:getAcVo()
    local acCfg = acLmzjVoApi:getCfg()
    local taskList = {}
    for k,v in pairs(acCfg.task) do
        for k2,v2 in pairs(v) do
            table.insert(taskList, v2)
        end
    end

    if vo.task==nil then
    	return false
    end
    
    for k,taskCfg in pairs(taskList) do
    	local isDraw = false
	    local isDraw_vip = false
	    for k,v in pairs(vo.tr or {}) do
	        for k2,v2 in pairs(v[1]) do
	            if tonumber(RemoveFirstChar(k))==taskCfg.type and v2==taskCfg.index then
	                isDraw = true
	            end
	        end
	        for k2,v2 in pairs(v[2]) do
	            if tonumber(RemoveFirstChar(k))==taskCfg.type and v2==taskCfg.index then
	                isDraw_vip = true
	            end
	        end
	    end

	    local curProNum = 0
	    local needProNum = taskCfg.para1
	    if taskCfg.type==1 then
	        curProNum = vo.b and vo.b[taskCfg.para2] and vo.b[taskCfg.para2][1] or 0
	    elseif taskCfg.type==2 then
	        curProNum = vo.task and vo.task[taskCfg.para2] or 0
	    elseif taskCfg.type==3 then
	        curProNum = vo.task and vo.task.f and vo.task.f[taskCfg.para2] or 0
	    end
	    curProNum = math.min(curProNum, needProNum)

	    print("fsljflsdfjds....", k, curProNum, needProNum, isDraw_vip, vo.zgFlag, isDraw)
	    if curProNum>=needProNum then
	        if isDraw==false or (isDraw_vip==false and vo.zgFlag and vo.zgFlag>0) then
	            return true
	        end
	    end
    end
    return false
end

function acLmzjVoApi:isEnd()
	local vo=self:getAcVo()
	if vo and base.serverTime<vo.et then
		return false
	end
	return true
end

-- 活动主界面
function acLmzjVoApi:showDialog(layerNum)
	require "luascript/script/game/scene/gamedialog/activityAndNote/acLmzjDialog"
	local openDialog=acLmzjDialog:new()
	local tabTb ={}
	local vd = openDialog:init("panelBg.png", true, CCSizeMake(768, 800), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), tabTb, nil, nil, getlocal("activity_lmzj_title"), true, layerNum);
	sceneGame:addChild(vd,layerNum + 1)
end

-- 特权弹板
function acLmzjVoApi:showVipSD(layerNum, callBack)
    local td = acLmzjVipSD:new(callBack)
    local params = {layerNum = layerNum, titleStr = "", width = G_SW, height = G_SH, dataTb={}}
    td:init(params)
end

-- 开始游戏需要传后端参数，统计每种颜色船数量
function acLmzjVoApi:getChapterShipColorTb(chapterIdx)
	local cfg = self:getCfg()
	local chapterCfg = cfg.chapter[chapterIdx]
	-- 1红 2绿 3深蓝 4黄 5紫  6浅蓝 7橘黄 8粉
	local colorTb = {0,0,0,0,0,0,0,0}
	for k,v in pairs(chapterCfg.shipTroops) do
		local color = cfg.giftlist[v.id].color
		colorTb[color] = colorTb[color] + 1
	end
	return colorTb, #chapterCfg.shipTroops
end

-- 获取关卡的星级
function acLmzjVoApi:getStarByChapter(chapterId)
	local vo=self:getAcVo()
	local cfg=self:getCfg()
	if vo.b and vo.b[chapterId] then
		local curPro = vo.b[chapterId][1]
		local starTb = cfg.barrier[chapterId].star
		for i=#starTb,1,-1 do
			if curPro>=starTb[i] then
				return i
			end
		end
	end
	return 0
end


-- 获取关卡的星级
function acLmzjVoApi:getAllChapterStar()
	local vo=self:getAcVo()
	local cfg=self:getCfg()
	local totalStarNum = 0
	for k,v in pairs(cfg.barrier) do
		totalStarNum = totalStarNum + self:getStarByChapter(k)
	end
	return totalStarNum
end


function acLmzjVoApi:isToday()
	local isToday=false
	local vo = self:getAcVo()
	if vo and vo.t then
		isToday=G_isToday(vo.t)
	end
	return isToday
end

function acLmzjVoApi:getItemBuyNum(idx)
	local vo=self:getAcVo()
	if self:isToday()==true then
        return vo.buy and vo.buy["i"..idx] or 0
    else
        return 0
    end
end


function acLmzjVoApi:getDailyGiftLeftNum()
	local vo=self:getAcVo()
	local cfg=self:getCfg()

    local hasBuy = self:getItemBuyNum(vo.getWayItemIdx)
    local maxNum = cfg["cost"..vo.getWayItemIdx][2]
    return (maxNum-hasBuy), maxNum
end

function acLmzjVoApi:getDailyGiftProp()
	local vo=self:getAcVo()
	local cfg=self:getCfg()

    return vo.getWayItemIdx and FormatItem(cfg["prop"..vo.getWayItemIdx],nil,true)[1] or nil
end

function acLmzjVoApi:getDailyGiftCostGems()
	local vo=self:getAcVo()
	local cfg=self:getCfg()

    return cfg["cost"..vo.getWayItemIdx][1]
end

function acLmzjVoApi:requestDailyGiftBuy(callBack,num)
	local vo=self:getAcVo()
	local cfg=self:getCfg()
    local function reqCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true and sData.data.lmzj then
            self:updateData(sData.data.lmzj)
            FormatItem2(sData.data.lmzj.reward, true, true)
            if callBack then
                callBack()
            end
        end
    end
    socketHelper:lmzj_buy(vo.getWayItemIdx, num, reqCallBack)
end

function acLmzjVoApi:getFreePortNumByChapter(chapterId)
	local vo=self:getAcVo()
	local cfg=self:getCfg()
	local barrierCfg = cfg.barrier[chapterId]
	local buyNum = vo.s and vo.s["s"..chapterId] or 0
	local buyNextNeedGold = cfg.unlock[buyNum+1] or 99999999
	return barrierCfg.free+buyNum, buyNextNeedGold
end