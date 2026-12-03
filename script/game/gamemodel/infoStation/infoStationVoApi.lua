-- 卫星情报站

require "luascript/script/config/gameconfig/infoStationCfg"

infoStationVoApi=
{   
    vo = nil,
}

-- 清理数据
function infoStationVoApi:clear()
    self.vo = nil
end

function infoStationVoApi:isOpen()
    local isOpen=G_checkSwitchOpen("infoStation")
    return isOpen
end

function infoStationVoApi:initData(data)
	if self.vo==nil then
		require "luascript/script/game/gamemodel/infoStation/infoStationVo"
        self.vo=infoStationVo:new()
    end
    self.vo:updateData(data)
end

function infoStationVoApi:getData(callBack)
    local function onRequestEnd(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
        	if sData.data and sData.data.armyGatherQueues and sData.data.armyGatherQueues.myid then
		    	self:setMyTeamId(sData.data.armyGatherQueues.myid)
		    end
            if sData.data.infostation~=nil then
            	self:initData(sData.data.infostation)
            	if callBack then
			    	callBack(sData.data.infostation)
			    end
            end

        end
    end
    socketHelper:infostation_init(onRequestEnd)
end

function infoStationVoApi:getVo()
	return self.vo
end

function infoStationVoApi:setBuildFlag(flag)
	self.flag=flag and 2 or 0
end

function infoStationVoApi:getBuildFlag()
	local saveHStr=G_getCache("infoStation_build_tip_time")
	local saveH=tonumber(saveHStr=="" and "0" or saveHStr)

	local curH=math.floor((base.serverTime-G_getWeeTs(base.serverTime))/3600)
	curH=self:getNextH(curH)
	if timeNum==0 or curH~=saveH then
		self.flag=1
	end

	local zeroNum=G_getWeeTs(base.serverTime)
	if infoStationCfg and base.serverTime-zeroNum>3*3600 and base.serverTime-zeroNum<infoStationCfg.refreshTime[1]*3600 then
		return -1
	end

	return self.flag
end

-- 根据几点查找下一次刷新的时间
function infoStationVoApi:getNextH(h)
	local cfgTb=infoStationCfg.refreshTime
	for k,v in pairs(cfgTb) do
		local stN=cfgTb[k-1] and cfgTb[k-1] or 0
		if stN==0 then
			for i=cfgTb[#cfgTb],24 do
				if i==h then
					return cfgTb[1]
				end
			end
		end
		for i=stN,v-1 do
			if i==h then
				return v
			end
		end
	end
	return 0
end

-- 获取雷达进度
function infoStationVoApi:getLDPro()
	local allNum=self.vo.tnum
	local cfg=infoStationCfg.radarList
	local curLv=math.min(cfg[#cfg].lv, self.vo.level+1)
	local curMaxNum=0
	for k,v in pairs(cfg) do
		if curLv==v.lv then
			curMaxNum=v.upNums or 0
			return allNum,curMaxNum
		end
	end
	return 0, 0
end

-- 距离下次刷新时间
function infoStationVoApi:getNextRefreshTime()
	local cfg=infoStationCfg.refreshTime
	local preTime=self.vo.rt==0 and base.serverTime or self.vo.rt
	local nextTime=0
	local zeroNum=G_getWeeTs(base.serverTime)
	if base.serverTime>zeroNum+3600*cfg[#cfg] then
		zeroNum=zeroNum+3600*24
	end
	for k,v in pairs(cfg) do
		local nt=zeroNum+v*3600

		if preTime<nt and nt>base.serverTime then
			return GetTimeStr(nt-base.serverTime)
		end
	end
	return "00:00"
end

-- 根据所有情报信息计算出绘制比例
function infoStationVoApi:getMapS()
	local px=playerVoApi:getMapX()
	local py=playerVoApi:getMapY()

	-- 找到四个边界点极值
	local ms=1000
	for k,v in pairs(self.vo.allInfo) do
		local posTb=v[2][3]
		if posTb[1] then
			local disNum=G_getDistance(px, py, posTb[1], posTb[2])
			ms=math.min(ms, 300/disNum)
		else
			local sx=math.random(1,100)
			local sy=math.random(1,100)
			self.vo.allInfo[k][2][3]={sx, sy}
			local disNum=G_getDistance(px, py, sx, sy)
			ms=math.min(ms, 300/disNum)
		end
	end

	return ms
end

function infoStationVoApi:getMapSpeed()
	return infoStationCfg.speedRate
end

function infoStationVoApi:getMapNpcName(landType)
	return getlocal("infoStation_name_"..(landType))
end

-- 主界面
function infoStationVoApi:showMainDialog(layerNum)
	local function callBack()
	    require "luascript/script/game/scene/gamedialog/infoStation/infoStationDialog"
	    local td=infoStationDialog:new()
	    local tbArr={}
	    local dialog = td:init("panelBg.png", true, CCSizeMake(600,900), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), nil, nil, nil, getlocal("sample_build_name_118"),true,3)
	    sceneGame:addChild(dialog,3)
	end
	local function infoCallBack()
		if spyVoApi:isOpen() == true then
			local function spyCallBack()
				callBack()
			end
			spyVoApi:initData(spyCallBack)
		else
			callBack()
		end
	end
	self:getData(infoCallBack)
end

-- 雷达信息
function infoStationVoApi:showLdInfoPanel(layerNum)
  require "luascript/script/game/scene/gamedialog/infoStation/infoStationLDInfo"
  local sd=infoStationLDInfo:new()
  sd:init(layerNum+1)
end

-- 精准度提升
function infoStationVoApi:showTsInfoPanel(layerNum, refreshFun)
  require "luascript/script/game/scene/gamedialog/infoStation/infoStationTSInfo"
  local sd=infoStationTSInfo:new()
  sd:init(layerNum+1, refreshFun)
end

-- 怪物信息
function infoStationVoApi:showMInfoPanel(layerNum, infoIdx, island, refreshFun, isYzrqBoss)
  require "luascript/script/game/scene/gamedialog/infoStation/infoStationMInfo"
  local sd=infoStationMInfo:new()
  sd:init(layerNum+1, infoIdx, island, refreshFun, isYzrqBoss)
end

-- 世界地图点击目标弹出信息框
function infoStationVoApi:showMapInfo(layerNum, infoIdx, island)
    local function callBack(data)
    	if data and data.rinfo and #data.rinfo>0 and island.type ~= G_landType_infoStation_t4  then
	    	if self:checkIsBoss(infoIdx) == true then
	    		local function refreshCallBack()
	    			self:showMInfoPanel(layerNum, infoIdx, island)
	    		end
	    		armyGatherVoApi:requestGatherGetQueue(refreshCallBack, true)
			else
	    		self:showMInfoPanel(layerNum, infoIdx, island)
	    	end
		elseif data and data.yinfo and #data.yinfo>0 then
			local isYzrqBoss = (island.type == G_landType_infoStation_t4)
	    	self:showMInfoPanel(layerNum, infoIdx, island, nil, true)
	    else
	    	smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("infoStation_fightError"),30)
	    end
	end
	self:getData(callBack)
end

-- 前往塔防
function infoStationVoApi:gotoTower(layerNum, cid, infoIdx, idx)
    require "luascript/script/game/towerDefense/core/TDMapScene"
    TDMapScene:showDialog(layerNum, cid, infoIdx, idx)

    StopBackGroundMusic()
    PlayBackGroundEffect(audioCfg.battleGround)
end

-- 是否为boss，可集结
function infoStationVoApi:checkIsBoss(infoIdx)
	if infoIdx == 4 then
		return true
	else
		return false
	end
end

function infoStationVoApi:checkGameCanSkip(idx)
	local vo = self:getVo()
	if vo and vo.gameSkipList and vo.gameSkipList[tostring(idx)] == 1 then
		return true
	end
	return false
end

-- 完成小游戏
function infoStationVoApi:requestGameEnd(idx,callBack)
	local function onRequestEnd(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            if sData.data.infostation~=nil then
            	self:initData(sData.data.infostation)
            	if callBack then
            		callBack()
            	end
            end
        end
    end
    socketHelper:infostation_game(idx, onRequestEnd)
end

