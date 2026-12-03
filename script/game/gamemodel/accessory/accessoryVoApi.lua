accessoryVoApi=
{
	fbag=nil,				--碎片背包,格式{fVo,fVo,fVo}
	abag=nil,				--配件背包,格式{aVo,aVo,aVo}
	equip=nil,				--坦克的装备配件信息,格式{t1={p1=aVo,p2=aVo,p3=aVo},t2={},t3={},t4={}}
	props={},				--所有道具的数目
	shopProps={p8=0,p9=0,p10=0},		--用户商店兑换的道具
	unusedNum=0,			--可穿但是未穿的配件数目
	unusedNum2=0,           --可穿但是未穿的配件数目(屏蔽掉未开启的装备位)
	unUsedAccessory=nil,	--可穿但是未穿的配件table
	unusedNeedRefresh=false,--已有却没穿的配件信息需要刷新
	dataNeedRefresh=true,	--数据发生错误或者未初始化,需要彻底刷新

	ecVo=nil,	--关卡vo
	flag=-1,	--是否请求数据标示
	abagLeftNum=0,
	fbagLeftNum=0,
	ecNum=0,
	isInitEC=nil,
	guideStep=nil,
	succinct_level=1,
	succinct_exp=0,
	succ_at=0,
	supply_lineFlag=false,
	succinct_nums=nil,--精炼次数
	succinct_ts=nil,--上次精炼时间戳
	succinct_addLimit=nil,
    require "luascript/script/game/gamemodel/accessory/accessoryVo",
}

function accessoryVoApi:getSuccinct_nums(sType)
	if self.succinct_nums and self.succinct_nums[sType] and self.succinct_ts then
		if self.succinct_ts == 0 or G_isToday(self.succinct_ts) == false then
			return 0
		end
		return tonumber(self.succinct_nums[sType])
	end
	return 99
end

function accessoryVoApi:getSuccinct_level()
	return self.succinct_level
end
function accessoryVoApi:getSuccinct_exp()
	return self.succinct_exp
end

function accessoryVoApi:setSuccinct_level(level)
	self.succinct_level=level
end
function accessoryVoApi:setSuccinct_exp(exp)
	self.succinct_exp=exp
end

function accessoryVoApi:setSucc_at(succ_at)
	self.succ_at=succ_at
end

function accessoryVoApi:getSucc_at()
	return self.succ_at
end

function accessoryVoApi:setSupply_lineFlag(flag)
	self.supply_lineFlag=flag
end

function accessoryVoApi:getSupply_lineFlag()
	return self.supply_lineFlag
end

function accessoryVoApi:checkFree()
	local free
	if G_isToday(self.succ_at)==false then
		free = true
	else
		free = false
	end
	if free==true and self.succinct_level>=succinctCfg.privilege_2 and playerVoApi:getPlayerLevel()>=50 then
		return true
	end
	return false
end


function accessoryVoApi:updateSuccinctData(data)
	if data.m_exp then
		self.succinct_exp=data.m_exp
	end
	if data.m_level then
		self.succinct_level=data.m_level
	end

	if self.succinct_nums == nil then
		self.succinct_nums = {0,0,0}
	end
	if data.com then
		self.succinct_nums[1] = data.com--基础洗练每日金币洗练的次数
	end

	if data.hig then
		self.succinct_nums[2] = data.hig--（高级）洗练每日金币洗练的次数
	end

	if data.gt then
		self.succinct_nums[3] = data.gt--（大师）每日金币洗练的次数
	end
	if data.lt then
		self.succinct_ts = data.lt--上次金币洗练的时间
	end

	for tid,tank in pairs(data.used) do
		for part,acc in pairs(tank) do
			self.equip[tid][part].succinct=acc[4]
		end
	end

	-- 更新本地数据
	self:setDataInLocal()
	
	eventDispatcher:dispatchEvent("accessory.data.refresh",{type={4}})
end



function accessoryVoApi:clear()
	if self.fbag then
		for k,v in pairs(self.fbag) do
			self.fbag[k]=nil
		end
	end
	self.fbag=nil
	if self.abag then
		for k,v in pairs(self.abag) do
			self.abag[k]=nil
		end
	end
	self.abag=nil
	if self.equip then
		for k,v in pairs(self.equip) do
			self.equip[k]=nil
		end
	end
	self.equip=nil

	self.props={}
	self.unusedNum=0
	self.unusedNum2=0
	self.unusedNeedRefresh=false
	self.dataNeedRefresh=true

	self.ecVo=nil
	self.flag=-1
	self.abagLeftNum=0
	self.fbagLeftNum=0
	self.ecNum=0
	self.isInitEC=nil
	self.guideStep=nil
	self.succinct_addLimit=nil
end

function accessoryVoApi:updateAccData(data,callback)
	if data and data.data and data.data.accessory then
		self:onRefreshData(data.data.accessory)
		if data.data.accessory.addlimit then -- 使用道具增加的精炼次数
			self.succinct_addLimit = data.data.accessory.addlimit
		end
		if(callback~=nil)then
			callback()
		end
		if data.data.accessory.m_exp then
			self.succinct_exp=data.data.accessory.m_exp
		end
		if data.data.accessory.m_level then
			self.succinct_level=data.data.accessory.m_level
		end

		-- 存储初始化之后拉过来的数据
		self:setDataInLocal()
	end
end

--从后台获取所有配件的信息
function accessoryVoApi:refreshData(callback,refreshFlag)
	if self.dataNeedRefresh == true or refreshFlag then
		local function onRequestEnd(fn,data)
			local ret,sData=base:checkServerData(data)
			if ret==true then
				self:updateAccData(sData,callback)
			end
		end
		socketHelper:getAllAccesory(onRequestEnd)
	else
		if callback then
			callback()
		end
	end
end

--从后台获取所有配件的信息
function accessoryVoApi:justRefreshData(callback)
	local function onRequestEnd(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true then
			self:updateAccData(sData,callback)
		end
	end
	socketHelper:getAllAccesory(onRequestEnd)
end

--只刷新装备的数据(战力引导页面使用)
function accessoryVoApi:refreshEquipData(data)
	if data then
		self.equip={t1={},t2={},t3={},t4={}}
		for tid,tank in pairs(data) do
			for part,acc in pairs(tank) do
				local aVo=accessoryVo:new()
				aVo:initWithData(acc)
				self.equip[tid][part]=aVo
			end
		end
	end
end

-- 判断某个位置是不是有可以装配或者可以替换的配件（本地存的数据）
function accessoryVoApi:hasNewPart(tankType, partID)
	local hasNew = false

	-- 本地存的相关模块数据
	local localEquipList
	local localAbag
	local localUnUsedAccessory

	local dataTb = self:formatLocalData()
	if dataTb ~= nil then
		if dataTb.equip and dataTb.equip["t"..tankType] then
			localEquipList = dataTb.equip["t"..tankType]
		end

		if dataTb.abag then
			localAbag = dataTb.abag
		end

		if dataTb.unUsedAccessory then
			localUnUsedAccessory = dataTb.unUsedAccessory
		end
	end

	local aVo
	if localEquipList and localEquipList["p"..partID] then
		aVo = localEquipList["p"..partID]
	end
	if aVo ~= nil then
		if(aVo.bind == 1)then -- 已经绑定的
			hasNew = false
		else -- 没绑定的（判断有没有可替换的更好的配件）
			if(localAbag ~= nil and #localAbag > 0)then
				-- 当前装配的配件的一些信息
				local maxQuality = tonumber(aVo:getConfigData("quality"))
				local maxRank = aVo.rank
				local maxLv = aVo.lv
				local maxAccessory = nil

				for k, v in pairs(localAbag) do
					if(v:getConfigData("tankID") == tankType and v:getConfigData("part") == partID)then
						local quality = tonumber(v:getConfigData("quality"))

	
						if(quality > maxQuality)then
							maxQuality = quality
							maxRank = v.rank
							maxLv = v.lv
							maxAccessory = v
							do break end
						elseif(quality == maxQuality)then
							if(v.rank > maxRank)then
								maxRank = v.rank
								maxLv = v.lv
								maxAccessory = v
								do break end
							elseif(v.rank == maxRank)then
								if(v.lv > maxLv)then
									maxLv = v.lv
									maxAccessory = v
									do break end
								end
							end
						end
					end
				end
				if(maxAccessory ~= nil)then
					hasNew = true
				end
			end
		end
	else -- 空的位置
		-- 是否有可以装配的配件
		local hasLeftA = (localUnUsedAccessory ~= nil and localUnUsedAccessory["t"..tankType] ~= nil and localUnUsedAccessory["t"..tankType]["p"..partID] ~= nil)

		-- 解锁了并且有可以装配的配件
		if self:checkPartUnlock(partID) and hasLeftA then 
			hasNew = true
		end
	end

	return hasNew
end

-- 判断仓库是不是有可合成的碎片（本地数据）
function accessoryVoApi:checkHasEnoughFragment()
	local isEnough = false

	-- 本地存的相关模块数据
	local localFBag

	local dataTb = self:formatLocalData()
	if dataTb ~= nil then
		if dataTb.fbag then
			localFBag = dataTb.fbag
		end
	end

    if(localFBag ~= nil and #localFBag > 0)then
        local maxFragment = nil
        for k, v in pairs(localFBag) do
            local aCfg = accessoryCfg.aCfg[v:getConfigData("output")]
			local partNum = v:getConfigData("part")
			-- 装配位解锁
			if self:checkPartUnlock(partNum) then
				if (v.num >= tonumber(v:getConfigData("composeNum"))) and v:getConfigData("quality") < 4 then
					maxFragment = v
				end
			end
			if(maxFragment ~= nil)then
				isEnough = true
				do break end
			end
        end

    end
	return isEnough
end

-- 把模块相关数据存到本地，便于处理建筑上的气泡提示（默认是现有的数据，当某个独立的数据发生变化是需要覆盖掉原来存储的）
-- 刚登录上来没初始化数据就使用相关道具的话，气泡的状态可能会发生改变
function accessoryVoApi:setDataInLocal(valueTb)
	local dataTb = {
		equip=self.equip,
		abag=self.abag,
		unUsedAccessory=self.unUsedAccessory,
		fbag=self.fbag
	}
	if valueTb ~= nil then
		if valueTb.equip then
			dataTb["equip"] = valueTb.equip
		end
		if valueTb.abag then
			dataTb["abag"] = valueTb.abag
		end
		if valueTb.unUsedAccessory then
			dataTb["unUsedAccessory"] = valueTb.unUsedAccessory
		end
		if valueTb.fbag then
			dataTb["fbag"] = valueTb.fbag
		end
	end
	local cacheData=G_Json.encode(dataTb)
	-- local cJson = G_Json.new()
	-- cJson.encode_sparse_array(true)
	-- local cacheData=cJson.encode(dataTb)

	local cacheKey = "accessory_buildTip_data@"..tostring(playerVoApi:getUid()).."@"..tostring(base.curZoneID)
	CCUserDefault:sharedUserDefault():setStringForKey(cacheKey, cacheData)
	CCUserDefault:sharedUserDefault():flush()

	self:refreshBuildFlag(1)
	self:refreshBuildFlag(2)
end

function accessoryVoApi:getDataInLocal()
	local cacheKey = "accessory_buildTip_data@"..tostring(playerVoApi:getUid()).."@"..tostring(base.curZoneID)
	local str= CCUserDefault:sharedUserDefault():getStringForKey(cacheKey)
	return str
end

-- 格式化本地存储的数据
function accessoryVoApi:formatLocalData()
	local localDataStr = self:getDataInLocal()
	local formatData = {
		fbag={},
		abag={},
		unUsedAccessory={},
		equip={t1={},t2={},t3={},t4={}}
	}
	local dataTb
	if localDataStr ~= "" and localDataStr ~= nil then
		dataTb = G_Json.decode(localDataStr)
		if dataTb.fbag then
			require "luascript/script/game/gamemodel/accessory/accessoryFragmentVo"
            for k,v in pairs(dataTb.fbag) do
				local fVo=accessoryFragmentVo:new()
				fVo:initWithData({id=v.id,num=v.num})
				table.insert(formatData.fbag,fVo)
			end
		end

		if dataTb.equip then
			for tid,tank in pairs(dataTb.equip) do
				for part,acc in pairs(tank) do
					local aVo=accessoryVo:new()
					aVo:initWithData({acc.type, acc.lv, acc.rank, acc.succinct, acc.bind, {acc.techID, acc.techLv}})
					formatData.equip[tid][part]=aVo
				end
			end
		end

		if dataTb.abag then
			for k,v in pairs(dataTb.abag) do
				local aVo=accessoryVo:new()
				aVo:initWithData({v.type, v.lv, v.rank, v.succinct, v.bind, {v.techID, v.techLv}})
				table.insert(formatData.abag,aVo)

				local partIDNum = aVo:getConfigData("part")
				local tankID="t"..aVo:getConfigData("tankID")
				local partID="p"..partIDNum

				if(formatData.equip[tankID]==nil or formatData.equip[tankID][partID]==nil)then
					if(formatData.unUsedAccessory[tankID]==nil)then
						formatData.unUsedAccessory[tankID]={}
					end
					if(formatData.unUsedAccessory[tankID][partID]==nil)then
						formatData.unUsedAccessory[tankID][partID]=aVo
					end
				end
			end
		end
	end
	return formatData
end

-- 建筑气泡提示
function accessoryVoApi:refreshBuildFlag(cueId) -- 1 可装配 2 仓库可组装
	local show = false
	if cueId == 1 then
		for i1 = 1, 4 do -- 战舰类型
			local flag = false
			for i2 = 1, 8 do -- 位置
				flag = self:hasNewPart(i1, i2)
				self:setLocalBuildBubbleFlag(cueId, flag, i1, i2)
			end
		end
	elseif cueId == 2 then
		show = self:checkHasEnoughFragment()
		self:setLocalBuildBubbleFlag(cueId, show)
	end
	return show
end

-- 建筑气泡提示（false 不展示 true 展示）
function accessoryVoApi:setLocalBuildBubbleFlag(cueId, flag, tankType, partID)
	local cacheKey = "accessory_buildTip@"..tostring(playerVoApi:getUid()).."@"..tostring(base.curZoneID).."@"..tostring(cueId)
	if cueId == 1 then
		cacheKey = "accessory_buildTip@"..tostring(playerVoApi:getUid()).."@"..tostring(base.curZoneID).."@"..tostring(cueId).."@"..tostring(tankType).."@"..tostring(partID)
	end
	CCUserDefault:sharedUserDefault():setStringForKey(cacheKey, flag==true and "true" or "false")
end


function accessoryVoApi:getLocalBuildBubbleFlag(cueId, tankType, partID)
	local showFlag = false
	local cacheKey = "accessory_buildTip@"..tostring(playerVoApi:getUid()).."@"..tostring(base.curZoneID).."@"..tostring(cueId)
	if cueId == 1 then
		cacheKey = "accessory_buildTip@"..tostring(playerVoApi:getUid()).."@"..tostring(base.curZoneID).."@"..tostring(cueId).."@"..tostring(tankType).."@"..tostring(partID)
	end
	local str= CCUserDefault:sharedUserDefault():getStringForKey(cacheKey)

	if str and str == "true" then
		showFlag = true
	else
		showFlag = false
	end

	return showFlag
end


-- 配件功能是否开放
function accessoryVoApi:checkFuncOpen()
	return base.ifAccessoryOpen == 1
end


function accessoryVoApi:onRefreshData(data)
	self.dataNeedRefresh=false
	self.fbag={}
	self.abag={}
	self.equip={t1={},t2={},t3={},t4={}}
	self.props={}
	local allBag=data
	if allBag ~= nil then
		if allBag.m_exp then
			self.succinct_exp=allBag.m_exp
		end
		if allBag.m_level then
			self.succinct_level=allBag.m_level
		end
		if(allBag.fragment~=nil)then
			require "luascript/script/game/gamemodel/accessory/accessoryFragmentVo"
            for k,v in pairs(allBag.fragment) do
				local fVo=accessoryFragmentVo:new()
				fVo:initWithData({id=k,num=v})
				table.insert(self.fbag,fVo)
			end
		end
		if(allBag.props~=nil)then
			for k,v in pairs(allBag.props) do
				self.props[k]=tonumber(v)
			end
		end
		if(allBag.used~=nil)then
			for tid,tank in pairs(allBag.used) do
				for part,acc in pairs(tank) do
					local aVo=accessoryVo:new()
					aVo:initWithData(acc)
					self.equip[tid][part]=aVo
				end
			end
		end
		self.unUsedAccessory={}
		self.unusedNum=0
		self.unusedNum2=0
		if(allBag.info~=nil)then
			for k,v in pairs(allBag.info) do
				local aVo=accessoryVo:new()
				aVo:initWithData(v)
				aVo.id=k
				table.insert(self.abag,aVo)
                local partIDNum = aVo:getConfigData("part")
				local tankID="t"..aVo:getConfigData("tankID")
				local partID="p"..partIDNum
				if(self.equip[tankID]==nil or self.equip[tankID][partID]==nil)then
					if(self.unUsedAccessory[tankID]==nil)then
						self.unUsedAccessory[tankID]={}
					end
					if(self.unUsedAccessory[tankID][partID]==nil)then
						if(self.unusedNum==nil)then
							self.unusedNum=1
						else
							self.unusedNum=self.unusedNum+1
						end
						if self:checkPartUnlock(partIDNum) == true then
							if(self.unusedNum2==nil)then
								self.unusedNum2=1
							else
								self.unusedNum2=self.unusedNum2+1
							end
						end
						self.unUsedAccessory[tankID][partID]=aVo
					end
				end
			end
		end

		if self.succinct_nums == nil then
			self.succinct_nums = {0,0,0}
		end
		if allBag.com then
			self.succinct_nums[1] = allBag.com--基础洗练每日金币洗练的次数
		end

		if allBag.hig then
			self.succinct_nums[2] = allBag.hig--（高级）洗练每日金币洗练的次数
		end

		if allBag.gt then
			self.succinct_nums[3] = allBag.gt--（大师）每日金币洗练的次数
		end
		if allBag.lt then
			self.succinct_ts = allBag.lt--上次金币洗练的时间
		end

		self.unusedNeedRefresh=true
		self:sort()
	end
	return true
end

function accessoryVoApi:updateUnUsedAccessoryNum2()
	self.unusedNum2 = 0
	if self.unUsedAccessory then
        for k,v in pairs(self.unUsedAccessory) do
       	    for k1,v1 in pairs(v) do
       	   	    local partIDNum = v1:getConfigData("part")
       	   	    if partIDNum and self:checkPartUnlock(partIDNum) == true then
                    self.unusedNum2=self.unusedNum2+1
       	   	    end
       	    end
        end
	end
	self.unusedNeedRefresh=true
end

function accessoryVoApi:sort(type)
	local function sortFuncA(a,b)
		if(a:getConfigData("quality")==b:getConfigData("quality"))then
			if(a.rank==b.rank)then
				if(a.lv==b.lv)then
					if tonumber(a:getConfigData("tankID")) == tonumber(b:getConfigData("tankID")) then
                        return  tonumber(RemoveFirstChar(a:getConfigData("aid"))) < tonumber(RemoveFirstChar(b:getConfigData("aid")))
					else
						return tonumber(a:getConfigData("tankID"))<tonumber(b:getConfigData("tankID"))
					end
				else
					return a.lv>b.lv
				end
			else
				return a.rank>b.rank
			end
		else
			return tonumber(a:getConfigData("quality"))>tonumber(b:getConfigData("quality"))
		end
	end
	if(type==nil or type==1)then
		table.sort(self.abag,sortFuncA)
	end
	local function sortFuncF(a,b)
		if(a.id=="f0")then
			return true
		elseif(b.id=="f0")then
			return false
		end
		if(a:getConfigData("quality")==b:getConfigData("quality"))then
			local aCfgA=accessoryCfg.aCfg[a:getConfigData("output")]
			local aCfgB=accessoryCfg.aCfg[b:getConfigData("output")]
			if(aCfgA.tankID==aCfgB.tankID)then
				return tonumber(aCfgA.part)<tonumber(aCfgB.part)
			else
				return tonumber(aCfgA.tankID)<tonumber(aCfgB.tankID)
			end
		else
			return tonumber(a:getConfigData("quality"))>tonumber(b:getConfigData("quality"))
		end
	end
	if(type==nil or type==2)then
		table.sort(self.fbag,sortFuncF)
	end
end

-- 配件车间（点击建筑）
function accessoryVoApi:showAccessoryDialog(parent, layerNum)
	local function callback()
		G_cancleLoginLoading()
		if base.accessory2017==1 then
			require "luascript/script/game/scene/gamedialog/accessory/new/accessoryDialogNew"
		else
			require "luascript/script/game/scene/gamedialog/accessory/accessoryDialog"
        end
        local td=accessoryDialog:new()
		local tbArr={getlocal("accessory_title_1"),getlocal("accessory_title_3")}
		local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tbArr,nil,nil,getlocal("accessory"),true,layerNum)
		parent:addChild(dialog,layerNum)
	end
	G_showLoginLoading()
	if(self.dataNeedRefresh==true)then
		self:refreshData(callback)
	else
		callback()
	end
end

--弹出补给线面板
function accessoryVoApi:showSupplyDialog(layerNum,loadPlist)
	local function callback()
		accessoryVoApi:setSupply_lineFlag(true)
		require "luascript/script/game/scene/gamedialog/accessory/accessorySupplyDialog"
        local td=accessorySupplyDialog:new(nil,loadPlist)
		local tbArr={}
		local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tbArr,nil,nil,getlocal("accessory_title_2"),true,layerNum)
		sceneGame:addChild(dialog,layerNum)
	end
	if(self.dataNeedRefresh==true)then
		self:refreshData(callback)
	else
		callback()
	end
end

--弹出配件信息小面板
--param layerNum: 显示层次
--param type: 1是配件, 2是碎片, 3是道具
--param data: 数据
--param parent: 父UI
--param tankID: 坦克ID
--param partID: 部位ID
--param canSell: 是否可以出售
function accessoryVoApi:showSmallDialog(layerNum,type,data,parent,tankID,partID,canSell,hideBtn,tempFun)
	require "luascript/script/game/scene/gamedialog/accessory/accessorySmallDialog"
	local smallDialog=accessorySmallDialog:new()
	smallDialog:init(layerNum,type,data,parent,tankID,partID,canSell,hideBtn,tempFun)
	return smallDialog
end

--弹出配件操作面板
--只有穿着的配件弹出该面板
--param layerNum: 显示层次
--param tankID,partID: 装备位置
function accessoryVoApi:showOprateDialog(layerNum,tankID,partID)
	if base.accessory2017==1 then
		require "luascript/script/game/scene/gamedialog/accessory/new/accessoryOperateDialogNew"
	else
		require "luascript/script/game/scene/gamedialog/accessory/accessoryOperateDialog"
	end
	local td=accessoryOperateDialog:new(tankID,partID)
	local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),{},nil,nil,getlocal("accessory"),true,layerNum)
	sceneGame:addChild(dialog,layerNum)
end

--弹出配件分解面板
--param layerNum: 显示层次
--param type: 1是配件, 2是碎片
--param voData: 数据
--param parent: 父UI
function accessoryVoApi:showDecomposeDialog(layerNum,type,voData,parent)
	require "luascript/script/game/scene/gamedialog/accessory/accessoryDecomposeDialog"
	local smallDialog=accessoryDecomposeDialog:new()
	smallDialog:init(layerNum,type,voData,parent)
	return smallDialog
end

--批量分解的面板
--param type: 1是配件, 2是碎片
function accessoryVoApi:showBulkSaleDialog(type,layerNum)
	require "luascript/script/game/scene/gamedialog/accessory/accessoryBulkSaleDialog"
	local smallDialog=accessoryBulkSaleDialog:new(type)
	smallDialog:init(layerNum)
	return smallDialog
end

--显示来源面板
--param type: 1是配件, 2是碎片, 3是道具
--param id: 数据的ID
function accessoryVoApi:showSourceDialog(type,id,layerNum)
	if type == 3 then
		local data = accessoryVoApi:getPropFormatData(id)
		accessoryVoApi:showSmallDialog(layerNum,type,data)
	end
end

--显示突破面板
--param fvo: 要突破的碎片数据
function accessoryVoApi:showEvolutionDialog(tankID,partID,layerNum)
	require "luascript/script/game/scene/gamedialog/accessory/accessoryEvolutionDialog"
	local smallDialog=accessoryEvolutionDialog:new(tankID,partID)
	smallDialog:init(layerNum)
	return smallDialog
end

--强化改造精炼科技的面板
function accessoryVoApi:showEquipDialog(tankID,partID,layerNum,defaultTab)
	if base.accessory2017==1 then
		require "luascript/script/game/scene/gamedialog/accessory/new/accessoryEquipDialogNew"
		require "luascript/script/game/scene/gamedialog/accessory/new/accessoryEquipDialogTabSmeltNew"
		require "luascript/script/game/scene/gamedialog/accessory/new/accessoryEquipDialogTabPurifyNew"
		require "luascript/script/game/scene/gamedialog/accessory/new/accessoryEquipDialogTabTechNew"
		if base.accessoryMUpSwitch == 1 then
	        require "luascript/script/game/scene/gamedialog/accessory/new/accessoryEquipDialogTabUpgrade2New"
		else
			require "luascript/script/game/scene/gamedialog/accessory/new/accessoryEquipDialogTabUpgradeNew"
		end
	else
		require "luascript/script/game/scene/gamedialog/accessory/accessoryEquipDialog"
		if base.accessoryMUpSwitch == 1 then
	        require "luascript/script/game/scene/gamedialog/accessory/accessoryEquipDialogTabUpgrade2"
		else
			require "luascript/script/game/scene/gamedialog/accessory/accessoryEquipDialogTabUpgrade"
		end
		require "luascript/script/game/scene/gamedialog/accessory/accessoryEquipDialogTabSmelt"
		require "luascript/script/game/scene/gamedialog/accessory/accessoryEquipDialogTabPurify"
		require "luascript/script/game/scene/gamedialog/accessory/accessoryEquipDialogTabTech"
	end
	
	local tbArr={getlocal("upgrade"),getlocal("smelt")}
	local data=accessoryVoApi:getAccessoryByPart(tankID,partID)
	if data==nil then
		do return end
	end
	if(accessoryVoApi:succinctIsOpen() and data:getConfigData("quality")>2)then
		table.insert(tbArr,getlocal("purifying"))
	end
	if(data.bind==1 and playerVoApi:getPlayerLevel()>=50 and data:getConfigData("quality")>3 and base.accessoryTech==1)then
		table.insert(tbArr,getlocal("alliance_skill"))
	end
	local td=accessoryEquipDialog:new(tankID,partID,defaultTab,tbArr)
	local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tbArr,nil,nil,getlocal("accessory"),true,layerNum)
	sceneGame:addChild(dialog,layerNum)
end

--配件绑定的小面板
function accessoryVoApi:showBindSmallDialog(tankID,partID,layerNum)
	require "luascript/script/game/scene/gamedialog/accessory/accessoryBindSmallDialog"
	local sd=accessoryBindSmallDialog:new(tankID,partID)
	sd:init(layerNum)
	return sd
end

--检查是否可以强化
--param tankID partID: 配件装配的部位
--param paramAvo: 如果强化的是背包中配件, 就要传这个aVo进来
--return 0: 可以强化; 1: 配件不存在; 2: 资源不足; 3: 玩家等级不足; 4:达到强化上限
function accessoryVoApi:checkCanUpgrade(tankID,partID,paramAvo)
	local aVo
	if(tankID~=nil and partID~=nil)then
		if(self.equip~=nil and self.equip["t"..tankID]~=nil)then
			aVo=self.equip["t"..tankID]["p"..partID]
		end
	else
		aVo=paramAvo
	end
	if(aVo==nil)then
		return 1
	end
	local lv=aVo.lv
	local has=playerVoApi:getGold()
	local part=tonumber(aVo:getConfigData("part"))
	local need=accessoryCfg["upgradeResource"..aVo:getConfigData("quality")][part][lv+1]
	if(need==nil or aVo.lv>=playerVoApi:getMaxLvByKey("roleMaxLevel"))then
		return 4
	end
	local buffData = G_findBuffData("b7")
    if buffData then
    	need=need.gold*(1-buffData.rate)
    else
		need=need.gold
	end
	if(has<need)then
		return 2
	end
	has=playerVoApi:getPlayerLevel()
	need=lv+1
	if(has<need)then
		return 3
	end
	return 0
end

--检查是否可以精炼
--param tankID partID: 配件装配的部位
--param paramAvo: 如果是精炼背包里面的配件，就传这个参数
--return 0: 可以精炼; 1: 配件不存在; 21:道具1不足; 22: 道具2不足; 23: 道具3不足; 24: 道具4不足; 3: 达到等级上限
function accessoryVoApi:checkCanSmelt(tankID,partID,paramAvo)
	local aVo
	if(tankID~=nil and partID~=nil)then
		if(self.equip~=nil and self.equip["t"..tankID]~=nil)then
			aVo=self.equip["t"..tankID]["p"..partID]
		end
	else
		aVo=paramAvo
	end
	if(aVo==nil)then
		return 1
	end
	if(aVo.rank>=self:getSmeltMaxRank(aVo:getConfigData("quality")))then
		return 3
	end
	local rank=aVo.rank
	local needTb=accessoryCfg["smeltPropNum"..aVo:getConfigData("quality")][rank+1]
	for i=1,4 do
		local has=self.props["p"..i] or 0
		local needNum=needTb["p"..i]
		if(has<needNum)then
			return 20+i
		end
	end
	return 0
end

--检查配件是否可以被穿上
--param aVo: 配件的vo
--return true or false
function accessoryVoApi:checkCanWare(aVo)
	if(aVo==nil)then
		return false
	end
	local type=aVo.type
	local part=accessoryCfg.aCfg[type].part
	if(part>accessoryCfg.unLockPart)then
		return false
	end
	local needLv=accessoryCfg.partUnlockLv[tonumber(part)]
	if(playerVoApi:getPlayerLevel()<needLv)then
		return false
	end
	return true
end

--检查配件位是否解锁
function accessoryVoApi:checkPartUnlock(partID)
	if(partID~=nil and partID>accessoryCfg.unLockPart)then
		return false
	end
	local unlockLv=tonumber(accessoryCfg.partUnlockLv[partID])
	if(unlockLv==nil)then
		return false
	else
		if(playerVoApi:getPlayerLevel()<unlockLv)then
			return false
		else
			return true
		end
	end
end

--获取配件背包剩余空格数
function accessoryVoApi:getABagLeftGrid()
	if self.abag~=nil then
		local used=0
		for k,v in pairs(self.abag) do
			if v~=nil then
				used=used+1
			end
		end
		return accessoryCfg.aCapacity-used
	else
		return 0
	end
end

--获取碎片背包剩余空格数
function accessoryVoApi:getFBagLeftGrid()
	if self.fbag~=nil then
		local used=0
		for k,v in pairs(self.fbag) do
			if(v~=nil and v.num>0)then
				used=used+1
			end
		end
		return accessoryCfg.fCapacity-used
	-- else
	-- 	return self.fbagLeftNum
	end
end

--获取强化的成功率
--param tankID,partID: 如果是强化穿在身上的配件，那么传这两个字段; amletNum: 使用强化符的数目, 如果要获取默认值的话只要传0即可; paramAvo: 如果是强化背包里面配件, 直接传Vo进来
--return 强化的成功率(x100)
function accessoryVoApi:getUpgradeProbability(tankID,partID,amuletNum,paramAvo)
	local aVo
	if(tankID~=nil and partID~=nil)then
		if(self.equip~=nil and self.equip["t"..tankID]~=nil)then
			aVo=self.equip["t"..tankID]["p"..partID]
		end
	else
		aVo=paramAvo
	end
	if(aVo==nil)then
		return 0
	end
	local lv=aVo.lv
	local cfgValue=accessoryCfg["upgradeProbability"..aVo:getConfigData("quality")][lv+1]
	if(cfgValue==nil)then
		return 0
	end
	if(amuletNum==nil)then
		amuletNum=0
	end
	local amuletAdd=amuletNum*accessoryCfg.amuletProbality
	local result=cfgValue+amuletAdd
	if(result>100)then
		result=100
	end
	return result
end

--得到配件强化成功率达到100%所需要的工具箱的数量
function accessoryVoApi:getUpgradeNeedAmuletNum(tankID,partID,amuletNum,paramAvo)
	if paramAvo and paramAvo.lv and paramAvo.lv>=playerVoApi:getMaxLvByKey("roleMaxLevel")then
		return 0
	else
		local basePercent=self:getUpgradeProbability(tankID,partID,0,paramAvo)
		--vip合成几率加成
		local addRate=self:getVipUpgradeAddRate()
		if addRate>0 then
			basePercent=basePercent+math.ceil(basePercent*addRate)
		end
		if basePercent>100 then
			basePercent=100
		end

		return math.ceil((100-basePercent)/accessoryCfg.amuletProbality)
	end
end
--得到配件强化到最大等级的相关信息
function accessoryVoApi:getUpgradeMaxInfo(paramAvo,maxLevel,isUseAmulet)
	if paramAvo and maxLevel > 0 then
		local needResource=0--最大强化次数所需要的资源数量
		local needAmulet = 0 --最大强化次数每次强化100%所需要的工具箱总数量
		local needAmuletTb = {}--最大强化次数每次强化100%所需要的工具箱数量集合
		local nextLvNeedRes = -1--下一级需要
		local nextLvNeedAmulet = 0--下一级需要
		local partID=tonumber(paramAvo:getConfigData("part"))
		local needResourceCfg = accessoryCfg["upgradeResource"..paramAvo:getConfigData("quality")][partID]
		local fLen = 0--配置支持的最大强化等级
		local endFlag = 0--中断原因  1资源不足   2工具箱不足  3玩家等级不足
		if needResourceCfg then
			local cfgLen = SizeOfTable(needResourceCfg)
			if paramAvo.lv < cfgLen then
                maxLevel = math.min(maxLevel,playerVoApi:getPlayerLevel()-paramAvo.lv)
				fLen = math.min(maxLevel,cfgLen - paramAvo.lv)
				local amuletCostCfg = accessoryCfg["upgradeProbability"..paramAvo:getConfigData("quality")]
				if fLen > 0 then
					nextLvNeedRes = 0
					local has=playerVoApi:getGold()
					local p6Num = self:getUpgradeProp()
					local isEnd = false--是否因资源或工具箱不足而中断
					for i=paramAvo.lv+1, paramAvo.lv+fLen do
						--记录强化1次所需资源
						if i == paramAvo.lv+1 then
							if needResourceCfg[i] and needResourceCfg[i].gold then 
								nextLvNeedRes = needResourceCfg[i].gold
							end
							if isUseAmulet == true and amuletCostCfg and amuletCostCfg[i] then
                                local basePercent = amuletCostCfg[i]
								--vip合成几率加成
								local addRate=self:getVipUpgradeAddRate()
								if addRate>0 then
									basePercent=basePercent+math.ceil(basePercent*addRate)
								end
								if basePercent < 100 then
									--每级需要成功率达到100%需要消耗的工具箱
				                    local needCost = math.ceil((100-basePercent)/accessoryCfg.amuletProbality)
			                        --记录强化1次所需工具箱
			                        nextLvNeedAmulet = needCost
								end
							end
						end

						if needResourceCfg[i] and needResourceCfg[i].gold then
							--记录强化多次所需资源（不足1次是，记录1次需要的资源）
							local buffData = G_findBuffData("b7")
							local need=needResourceCfg[i].gold
						    if buffData then
						    	need=needResourceCfg[i].gold*(1-buffData.rate)
							end
							if has < needResource + need then
                                fLen = i - paramAvo.lv - 1
		                        isEnd = true
		                        endFlag = 1
							else
								needResource = needResource + need
							end
						end
						if isUseAmulet == true and amuletCostCfg and amuletCostCfg[i] then
							if isEnd == false then
								local basePercent = amuletCostCfg[i]
								--vip合成几率加成
								local addRate=self:getVipUpgradeAddRate()
								if addRate>0 then
									basePercent=basePercent+math.ceil(basePercent*addRate)
								end
								--每级需要成功率达到100%需要消耗的工具箱
			                    local needCost = 0
			                    if basePercent < 100 then
				                    needCost = math.ceil((100-basePercent)/accessoryCfg.amuletProbality)
		                        end
		                        if p6Num < needAmulet + needCost then
		                        	fLen = i - paramAvo.lv - 1
		                        	needResource = needResource - needResourceCfg[i].gold
		                        	isEnd = true
		                        	endFlag = 2
		                        else
		                        	needAmulet = needAmulet + needCost
		                        	table.insert(needAmuletTb,needCost)
		                        end
			                end
		                end
		                if isEnd == true then
		                	break
		                end
					end
			    else
			    	endFlag = 3
			    	nextLvNeedRes = 0
			    	local nextLv = paramAvo.lv+1
			    	if needResourceCfg[nextLv] and needResourceCfg[nextLv].gold then 
						nextLvNeedRes = needResourceCfg[nextLv].gold
					end
					if isUseAmulet == true and amuletCostCfg and amuletCostCfg[nextLv] then
                        local basePercent = amuletCostCfg[nextLv]
						--vip合成几率加成
						local addRate=self:getVipUpgradeAddRate()
						if addRate>0 then
							basePercent=basePercent+math.ceil(basePercent*addRate)
						end
						if basePercent < 100 then
							--每级需要成功率达到100%需要消耗的工具箱
		                    local needCost = math.ceil((100-basePercent)/accessoryCfg.amuletProbality)
	                        --记录强化1次所需工具箱
	                        nextLvNeedAmulet = needCost
						end
					end
				end
			end
		end
		return fLen,needResource,needAmulet,nextLvNeedRes,nextLvNeedAmulet,needAmuletTb,endFlag
	end
	return nil
end

--获取精炼所需要的保级符的数目
--param paramAvo: 直接传数据accessoryVo进来
--return 所需保级符的数目
function accessoryVoApi:getSmeltAmuletNum(paramAvo)
	local aVo=paramAvo
	local rank=aVo.rank
	local cfgTb=accessoryCfg["smeltPropNum"..aVo:getConfigData("quality")][rank+1]
	if(cfgTb==nil)then
		return 0
	end
	local cfgNum = tonumber(cfgTb["p5"])
	return cfgNum
end

--获取精炼需要的四种道具的数目
--param paramAvo: 直接传数据accessoryVo进来
--return 一个table,table的四个元素是四种道具的数目
function accessoryVoApi:getSmeltPropNum(paramAvo)
	local aVo=paramAvo
	local rank=aVo.rank
	local cfgTb=accessoryCfg["smeltPropNum"..aVo:getConfigData("quality")][rank+1]
	if(cfgTb==nil)then
		cfgTb={p1=0,p2=0,p3=0,p4=0,p5=0}
	end
	return cfgTb
end

--获取更换或者升级配件的时候需要的道具数目
--param paramAvo: 要进行操作的配件
--param techID: 要进行操作的科技，如果该ID等于配件当前科技的ID，那么就是升级，否则的话就是更换
--return 一个table,经过FormatItem之后的各个道具
function accessoryVoApi:getTechChangeProp(paramAvo,techID)
	local lv
	if(paramAvo.techLv==nil)then
		lv=1
	elseif(paramAvo.techID~=techID or paramAvo:techLvMax())then
		lv=paramAvo.techLv
	else
		lv=paramAvo.techLv + 1
	end
	local tankID="t"..paramAvo:getConfigData("tankID")
	local partID=paramAvo:getConfigData("part")
	local costCfg=accessorytechCfg.tankType[tankID][techID].cost[partID][lv]
	local result={}
	for key,tb in pairs(costCfg) do
		if(key=="props" or key=="fragment")then
			if(result["e"])then
				for id,num in pairs(tb) do
					result["e"][id]=num
				end
			else
				result["e"]=tb
			end
		elseif(key=="p")then
			result["p"]=tb
		end
	end
	result=FormatItem(result)
	return result
end

--根据配件ID获取配件数据
function accessoryVoApi:getAccessoryByID(id)
	local aVo=nil
	if(self.abag~=nil)then
		for k,v in pairs(self.abag) do
			if v.id==id then
				aVo=v
				break
			end
		end
	end
	return aVo
end

--获取配件的图标
--param type: 配件的配置ID; iconWidth: 图标里面的配件的尺寸; bgWidth: 整个图标的尺寸; callback: 点击事件
--是否只要图片名称，不要icon
function accessoryVoApi:getAccessoryIcon(type,iconWidth,bgWidth,callback,noIcon)
	local part=accessoryCfg.aCfg[type]["part"]
	local tank=accessoryCfg.aCfg[type]["tankID"]
	local quality=accessoryCfg.aCfg[type]["quality"]
	local iconSP="tank"..tank.."accessory_"..part..".png"
	local iconBg="accessoryIconBg_"..quality..".png"
	if(quality==1)then
		iconBg="iconBg_green.png"
	elseif(quality==2)then
		iconBg="iconBg_blue.png"
	elseif(quality==3)then
		iconBg="iconBg_purple.png"
	elseif(quality==4)then
		iconBg="iconBg_orange.png"
	end
	if noIcon == true then
		return iconSP,iconBg
	end
	local icon=GetBgIcon(iconSP,callback,iconBg,iconWidth,bgWidth)
	if(quality==5)then
		local function lightningRun( ... )
			if icon then
				local showTb={}
				local sizeTb={1,2,3,4}
				local lightNum=math.random(1,2)
				for i=1,lightNum do
					local tbNum=SizeOfTable(sizeTb)
					local sideIndex=math.random(1,tbNum)
					local value=sizeTb[sideIndex]
					table.insert(showTb,value)
					table.remove(sizeTb,sideIndex)
				end
				for k,v in pairs(showTb) do
					local index=v
					local lightning=CCParticleSystemQuad:create("public/aclightning.plist")
					local px,py
					if index==1 then
						px,py=icon:getContentSize().width/2,icon:getContentSize().height-10
						lightning:setRotation(90)
					elseif index==2 then
						px,py=icon:getContentSize().width-10,icon:getContentSize().height/2
					elseif index==3 then
						px,py=icon:getContentSize().width/2,10
						lightning:setRotation(90)
					elseif index==4 then
						px,py=10,icon:getContentSize().height/2
					end
					lightning:setPositionType(kCCPositionTypeGrouped)
					lightning:setPosition(ccp(px,py))
					lightning:setAutoRemoveOnFinish(true) --自动移除
					icon:addChild(lightning,2)
				end
			end
		end
		local actionFunc=CCCallFunc:create(lightningRun)
		local delay=CCDelayTime:create(0.4)
		local acArr=CCArray:create()
		acArr:addObject(delay)
		acArr:addObject(actionFunc)
		local seq=CCSequence:create(acArr)
		local repeatForever=CCRepeatForever:create(seq)
		icon:runAction(repeatForever)
	end

	local iconBox = CCSprite:createWithSpriteFrameName("accessoryBox_"..tank..".png")
	if iconBox then
		iconBox:setAnchorPoint(ccp(0.5,0.5))
		iconBox:setPosition(getCenterPoint(icon))
		iconBox:setScale(icon:getContentSize().width/iconBox:getContentSize().width)
        icon:addChild(iconBox)
	end
	local partIcon = CCSprite:createWithSpriteFrameName("accessoryPos_"..part..".png")
	if partIcon then
		partIcon:setAnchorPoint(ccp(1,1))
		partIcon:setPosition(icon:getContentSize().width,icon:getContentSize().height)
		partIcon:setScale(icon:getContentSize().width/partIcon:getContentSize().width * 0.32)
		icon:addChild(partIcon)
		partIcon:setTag(66)
	end
	return icon
end

--获取配件的图标
--param type: 配件的配置ID; iconWidth: 图标里面的配件的尺寸; bgWidth: 整个图标的尺寸; callback: 点击事件
function accessoryVoApi:getAccessoryIconNew(type,iconWidth,bgWidth,callback)
	local part=accessoryCfg.aCfg[type]["part"]
	local tank=accessoryCfg.aCfg[type]["tankID"]
	local iconSP="tank"..tank.."accessory_"..part..".png"
	local iconBg
	local quality=accessoryCfg.aCfg[type]["quality"]
	iconBg="accessoryIconBg_"..quality..".png"--"accessory_icon_bg_"..quality..".png"
	local icon=GetBgIcon(iconSP,callback,iconBg,iconWidth,bgWidth)
	if(quality==5)then
		local function lightningRun( ... )
			if icon then
				local showTb={}
				local sizeTb={1,2,3,4}
				local lightNum=math.random(1,2)
				for i=1,lightNum do
					local tbNum=SizeOfTable(sizeTb)
					local sideIndex=math.random(1,tbNum)
					local value=sizeTb[sideIndex]
					table.insert(showTb,value)
					table.remove(sizeTb,sideIndex)
				end
				for k,v in pairs(showTb) do
					local index=v
					local lightning=CCParticleSystemQuad:create("public/aclightning.plist")
					local px,py
					if index==1 then
						px,py=icon:getContentSize().width/2,icon:getContentSize().height-10
						lightning:setRotation(90)
					elseif index==2 then
						px,py=icon:getContentSize().width-10,icon:getContentSize().height/2
					elseif index==3 then
						px,py=icon:getContentSize().width/2,10
						lightning:setRotation(90)
					elseif index==4 then
						px,py=10,icon:getContentSize().height/2
					end
					lightning:setPositionType(kCCPositionTypeGrouped)
					lightning:setPosition(ccp(px,py))
					lightning:setAutoRemoveOnFinish(true) --自动移除
					icon:addChild(lightning,2)
				end
			end
		end
		local actionFunc=CCCallFunc:create(lightningRun)
		local delay=CCDelayTime:create(0.4)
		local acArr=CCArray:create()
		acArr:addObject(delay)
		acArr:addObject(actionFunc)
		local seq=CCSequence:create(acArr)
		local repeatForever=CCRepeatForever:create(seq)
		icon:runAction(repeatForever)
	end
	return icon
end

--获取碎片的图标
--param fVo: 碎片的配置ID; iconWidth: 图标里面的碎片的尺寸; bgWidth: 整个图标的尺寸; callback: 点击事件
function accessoryVoApi:getFragmentIcon(type,iconWidth,bgWidth,callback)
	local output=accessoryCfg.fragmentCfg[type]["output"]
	local iconSP
	local iconBox,partIcon
	if(output=="")then
		iconSP="accessoryFragment0.png"
		local icon
		if callback~=nil then
			icon=LuaCCSprite:createWithSpriteFrameName(iconSP,callback)
		else
			icon=CCSprite:createWithSpriteFrameName(iconSP)
		end
		icon:setScale(bgWidth/icon:getContentSize().width)

		local cfg = propCfg["p230"]
		local iconBgSp = CCSprite:createWithSpriteFrameName(cfg.iconbg)
		iconBgSp:setPosition(icon:getContentSize().width/2,icon:getContentSize().height/2)
		icon:addChild(iconBgSp,-1)
		return icon
	else
		local aCfg=accessoryCfg.aCfg[output]
		local tank=aCfg.tankID
		local part=aCfg.part
		iconSP="tank"..tank.."accessory_"..part..".png"
		iconBox = CCSprite:createWithSpriteFrameName("accessoryBox_"..tank..".png")
	    partIcon = CCSprite:createWithSpriteFrameName("accessoryPos_"..part..".png")
	end

	local quality=accessoryCfg.fragmentCfg[type]["quality"]
	local iconBg="accessoryIconBg_"..quality..".png"
	local icon=GetBgIcon(iconSP,callback,iconBg,iconWidth,bgWidth)
	
	if iconBox then
		iconBox:setAnchorPoint(ccp(0.5,0.5))
		iconBox:setPosition(getCenterPoint(icon))
		iconBox:setScale(icon:getContentSize().width/iconBox:getContentSize().width)
        icon:addChild(iconBox)
	end

	if partIcon then
		partIcon:setAnchorPoint(ccp(1,1))
		partIcon:setPosition(icon:getContentSize().width,icon:getContentSize().height)
		partIcon:setScale(icon:getContentSize().width/partIcon:getContentSize().width * 0.32)
		icon:addChild(partIcon)
		partIcon:setTag(66)
	end

	local fragmentSp = CCSprite:createWithSpriteFrameName("fragmentsuperscript.png")
	fragmentSp:setAnchorPoint(ccp(0,1))
	fragmentSp:setPosition(ccp(12,icon:getContentSize().height-12))
	icon:addChild(fragmentSp,3)	
	return icon
end

--根据碎片ID获取碎片数据
function accessoryVoApi:getFragmentByID(id)
	local fVo=nil
	if(self.fbag~=nil)then
		for k,v in pairs(self.fbag) do
			if v.id==id then
				fVo=v
				break
			end
		end
	end
	return fVo
end

function accessoryVoApi:getAccessoryBag()
	return self.abag
end

function accessoryVoApi:getFragmentBag()
	return self.fbag
end

-- 已装配的配件数据
function accessoryVoApi:getEquipedAcc()
	return self.equip
end

--获取某个坦克的某个部位上的配件
--param tankID: 哪种坦克(1~4); partID: 哪个部位(1~8)
function accessoryVoApi:getAccessoryByPart(tankID,partID)
	if(self.equip~=nil and self.equip["t"..tankID]~=nil)then
		return self.equip["t"..tankID]["p"..partID]
	end
	return nil
end

--获取某个坦克装备的配件信息
--param tankID: 哪种坦克(1~4)
function accessoryVoApi:getTankAccessories(tankID)
	if(self.equip~=nil)then
		return self.equip["t"..tankID]
	end
	return nil
end

--获取分解的产物
--param type: 1是分解配件, 2是分解碎片
--param vo: 碎片的vo或者配件的vo
--return 一个table, 4个元素是五种产物的数目, 一个数字, 是分解出来的水晶的数目
function accessoryVoApi:getSellItem(type,vo)
	local result={p1=0,p2=0,p3=0,p4=0,p8=0,p9=0,p10=0}
	local resource=0
	local quality=vo:getConfigData("quality")
	if(type==1)then
		for i=1,vo.lv do
			local upgradeResource=accessoryCfg["upgradeResource"..quality][tonumber(vo:getConfigData("part"))][i].gold
			resource=resource+upgradeResource
		end
		resource=resource*accessoryCfg.resolveupgradeResource
		for i=1,vo.rank do
			local upgradeProp=accessoryCfg["smeltPropNum"..quality][i]
			for j=1,4 do
				result["p"..j]=result["p"..j]+upgradeProp["p"..j]
			end
		end
		for i=1,4 do
			result["p"..i]=result["p"..i]*accessoryCfg.resolveRefineResource
		end
		result["p4"]=result["p4"]+accessoryCfg.resolveAccessoryProp["part"..vo:getConfigData("part")][tonumber(quality)]
		if(base.ecshop==1)then
			for i=8,10 do
				local propNum=accessoryCfg.resolveAccessoryCrystalsProp["part"..vo:getConfigData("part")][tonumber(quality)]["p"..i]
				if(propNum)then
					result["p"..i]=result["p"..i]+propNum
				end
			end
		end
	elseif(type==2)then
		result["p4"]=accessoryCfg.resolveFragmentProp[tonumber(quality)]*vo.num
		if(base.ecshop==1)then
			for i=8,10 do
				local propNum=accessoryCfg.resolveFragmentCrystalsProp["part"..vo:getConfigData("part")][tonumber(quality)]["p"..i]
				if(propNum)then
					result["p"..i]=result["p"..i]+propNum*vo.num
				end
			end
		end
	end
	return result,resource
end

--获取突破返还的道具
--param vo: 要突破的配件vo
--return 一个table, 4个元素是五种产物的数目, 一个数字, 是分解出来的水晶的数目
function accessoryVoApi:getEvolutionReturn(vo)
	local result={p1=0,p2=0,p3=0,p4=0}
	local resource=0
	local quality=vo:getConfigData("quality")
	for i=1,vo.lv do
		local upgradeResource=accessoryCfg["upgradeResource"..quality][tonumber(vo:getConfigData("part"))][i].gold
		resource=resource+upgradeResource
	end
	resource=resource*accessoryCfg.resolveupgradeResource
	for i=1,vo.rank do
		local upgradeProp=accessoryCfg["smeltPropNum"..quality][i]
		for j=1,4 do
			result["p"..j]=result["p"..j]+upgradeProp["p"..j]
		end
	end
	for i=1,4 do
		result["p"..i]=result["p"..i]*accessoryCfg.resolveRefineResource
	end
	result["p4"]=result["p4"]+accessoryCfg.resolveAccessoryProp["part"..vo:getConfigData("part")][tonumber(quality)]
	return result,resource
end

--获取万能碎片的数目
function accessoryVoApi:getMultiFragmentNum()
	if(self.fbag==nil)then
		return 0
	end
	for k,v in pairs(self.fbag) do
		if(v.id=="f0")then
			return v.num
		end
	end
	return 0
end

-- 配件新手引导到了第几步
-- 0是未开始引导
function accessoryVoApi:getGuideStep()
	if(self.guideStep==nil)then
	    local dataKey="accessoryGuide@"..tostring(playerVoApi:getUid()).."@"..tostring(base.curZoneID)
        local localData=CCUserDefault:sharedUserDefault():getStringForKey(dataKey)
        if(localData~=nil and localData~="")then
            self.guideStep=tonumber(localData)
        else
            self.guideStep=0
        end
	end
	return self.guideStep
end

--设置配件新手引导的步数
function accessoryVoApi:setGuideStep(step)
	self.guideStep=step
	local dataKey="accessoryGuide@"..tostring(playerVoApi:getUid()).."@"..tostring(base.curZoneID)
	CCUserDefault:sharedUserDefault():setStringForKey(dataKey,step)
	CCUserDefault:sharedUserDefault():flush()
end

function accessoryVoApi:addFragment(id,num)
	local fVo=self:getFragmentByID(id)
	if(fVo~=nil and fVo.num>0)then
		fVo.num=fVo.num+num
	else
		local leftGrid=self:getFBagLeftGrid()
		if(leftGrid==nil or leftGrid<=0)then
			return false
		else

		end
	end
	return true
end

--强化
--param tankID & partID: 强化穿在身上的配件, 坦克ID和部位确定要强化的配件ID; amuletNum: 使用的强化符数量
--param paramAvo: 强化背包里的配件, 要传这个字段
--param count: 强化次数
function accessoryVoApi:upgrade(tankID,partID,paramAvo,amuletNum,callback,count)
	self.upgradeTankID=tankID
	self.upgradePartID=partID
	self.upgradeAvo=paramAvo
	self.upgradeCallback=callback
	local function onRequestEnd(fn,data)
		local ret,sData=base:checkServerData(data)
		if(ret~=true)then
			self.dataNeedRefresh=true
			do return end
		end
		local aVo
		if(self.upgradeTankID~=nil)then
			aVo=self.equip["t"..self.upgradeTankID]["p"..self.upgradePartID]
		else
			aVo=self.upgradeAvo
		end
		local oldLv=aVo.lv
		local newLv=oldLv

		if sData.data.accessory~=nil then
			if sData.data.accessory.m_exp then
				self.succinct_exp=sData.data.accessory.m_exp
			end
			if sData.data.accessory.m_level then
				self.succinct_level=sData.data.accessory.m_level
			end
		end
		if(sData.data.accessory~=nil and sData.data.accessory.used~=nil)then
			for tid,tank in pairs(sData.data.accessory.used) do
				for part,acc in pairs(tank) do
					if tid=="t"..self.upgradeTankID and part=="p"..self.upgradePartID then
						newLv=tonumber(acc[2])
						self.equip["t"..self.upgradeTankID]["p"..self.upgradePartID].lv=newLv
					end
				end
			end

			-- 更新本地数据
			self:setDataInLocal()
		end
		local eventData={}
		if(self.upgradeAvo~=nil and sData.data.accessory~=nil and sData.data.accessory.info~=nil and sData.data.accessory.info[self.upgradeAvo.id]~=nil)then
			newLv=tonumber(sData.data.accessory.info[self.upgradeAvo.id][2])
			self.upgradeAvo.lv=newLv
			self:sort(1)
			table.insert(eventData,1)
		end
		local result
		local quality=aVo:getConfigData("quality")
		if(newLv>oldLv)then
			table.insert(eventData,4)
			result=true
			--发送刷屏消息
			if(quality==3 or quality==4)then
                -- if(newLv%10==0 and newLv>=20)then
                -- 强化至最大等级，发送系统公告
            	if newLv==playerVoApi:getMaxLvByKey("roleMaxLevel") then
                    local fullname={key="accessory_quality_"..quality,param={key=aVo:getConfigData("name"),param={}}}
                    local message={key="accessory_chat_msg_2",param={G_getShowNameForGm(playerVoApi:getUid(),playerVoApi:getPlayerName()),fullname,newLv}}
                    chatVoApi:sendSystemMessage(message)
				end
			end
		else
			result=false
		end
		-- local needResource=accessoryCfg["upgradeResource"..quality][tonumber(aVo:getConfigData("part"))][oldLv+1].gold
		-- local userResource=playerVoApi:getGold()
		-- if(result)then
		-- 	userResource=userResource-needResource
		-- else
		--     if(activityVoApi:checkActivityEffective("accessoryEvolution"))then
  --       		userResource=userResource-needResource*(accessoryCfg.upgradeFailReturnResource-activityCfg.accessoryEvolution.serverreward.moneyDecrease)
  --       	else
		-- 		userResource=userResource-needResource*accessoryCfg.upgradeFailReturnResource
		-- 	end
		-- end
		local xitu = sData.data.xitu
		if xitu then
			playerVoApi:setValue("gold",xitu)
		end
		if(sData.data.accessory.props~=nil)then
			self.props={}
			for k,v in pairs(sData.data.accessory.props) do
				self.props[k]=tonumber(v)
			end
			table.insert(eventData,3)
		end
		eventDispatcher:dispatchEvent("accessory.data.refresh",{type=eventData})
		if chapterTaskVoApi then
			chapterTaskVoApi:addTaskProgressByType("jq17")
		end
		if(self.upgradeCallback~=nil)then
			if sData.data.report ~= nil then
				self.upgradeCallback(oldLv,sData.data.report)
			else
				self.upgradeCallback(result)
			end
			self.upgradeCallback=nil
		end
		self.upgradeTankID=nil
		self.upgradePartID=nil
		self.upgradeAvo=nil
	end
	if count and count > 0 then--支持多次强化
		if(tankID~=nil)then
			socketHelper:accessoryBatchupgrade("t"..tankID,"p"..partID,nil,amuletNum,count,onRequestEnd)
		else
			socketHelper:accessoryBatchupgrade(nil,nil,paramAvo.id,amuletNum,count,onRequestEnd)
		end
	else
		if(tankID~=nil)then
			socketHelper:upgradeAccessory("t"..tankID,"p"..partID,nil,amuletNum,onRequestEnd)
		else
			socketHelper:upgradeAccessory(nil,nil,paramAvo.id,amuletNum,onRequestEnd)
		end
	end
end

--精炼
--param tankID & partID: 只能精炼穿在身上的配件, 坦克ID和部位确定要强化的配件ID; isUseAmulet: 是否使用保级符, true or false
--param paramAvo: 如果是强化背包里面的配件, 就把vo传进来
function accessoryVoApi:smelt(tankID,partID,paramAvo,isUseAmulet,callback)
	self.smeltTankID=tankID
	self.smeltPartID=partID
	self.smeltAvo=paramAvo
	self.smeltCallback=callback
	local function onRequestEnd(fn,data)
		local ret,sData=base:checkServerData(data)
		if(ret~=true)then
			self.dataNeedRefresh=true
			do return end
		end
		if sData.data.accessory~=nil then
			if sData.data.accessory.m_exp then
				self.succinct_exp=sData.data.accessory.m_exp
			end
			if sData.data.accessory.m_level then
				self.succinct_level=sData.data.accessory.m_level
			end
		end
		if(sData.data.accessory.used~=nil)then
			for tid,tank in pairs(sData.data.accessory.used) do
				for part,acc in pairs(tank) do
					self.equip[tid][part].lv=acc[2]
					self.equip[tid][part].rank=acc[3]
				end
			end

			-- 更新本地数据
			self:setDataInLocal()
		end
		local eventData={}
		if(sData.data.accessory.info~=nil and self.smeltAvo~=nil)then
			self.smeltAvo.rank=tonumber(sData.data.accessory.info[self.smeltAvo.id][3])
			self.smeltAvo.lv=tonumber(sData.data.accessory.info[self.smeltAvo.id][2])
			self:sort(1)
			table.insert(eventData,1)
		end
		if(sData.data.accessory.props~=nil)then
			self.props={}
			for k,v in pairs(sData.data.accessory.props) do
				self.props[k]=tonumber(v)
			end
			table.insert(eventData,3)
		end		
		--发送刷屏消息
		local aVo
		if(self.smeltAvo~=nil)then
			aVo=self.smeltAvo
		else
			aVo=self.equip["t"..self.smeltTankID]["p"..self.smeltPartID]
		end
		local quality=aVo:getConfigData("quality")
		if(quality==3 or quality==4)then
			-- if(aVo.rank>2)then
			-- 改造达到7级或者10级发送公告
			if(aVo.rank==7 or aVo.rank==10)then
				if(aVo~=nil)then
					-- local fullname=getlocal("accessory_quality_"..quality,{getlocal(aVo:getConfigData("name"))})
					--chatVoApi:sendSystemMessage(getlocal("accessory_chat_msg_3",{playerVoApi:getPlayerName(),fullname,aVo.rank}))
                    local fullname={key="accessory_quality_"..quality,param={key=aVo:getConfigData("name"),param={}}}
                    local message={key="accessory_chat_msg_3",param={G_getShowNameForGm(playerVoApi:getUid(),playerVoApi:getPlayerName()),fullname,aVo.rank}}
                    chatVoApi:sendSystemMessage(message)
				end
			end
		end
		table.insert(eventData,4)
		eventDispatcher:dispatchEvent("accessory.data.refresh",{type=eventData})
		if(self.smeltCallback~=nil)then
			self.smeltCallback()
			self.smeltCallback=nil
		end
		self.smeltTankID=nil
		self.smeltPartID=nil
		self.smeltAvo=nil
	end
	if(tankID~=nil)then
		socketHelper:smeltAccesory("t"..tankID,"p"..partID,nil,isUseAmulet,onRequestEnd)
	else
		socketHelper:smeltAccesory(nil,nil,paramAvo.id,isUseAmulet,onRequestEnd)
	end
end

--碎片合成配件
--param id: 要合成的碎片的id
--param useMulti: 是否使用万能碎片,true or false
function accessoryVoApi:compose(id,useMulti,callback)
	self.composeCallback=callback
	local function onRequestEnd(fn,data)
		local ret,sData=base:checkServerData(data)
		if(ret~=true or sData.data.accessory==nil or sData.data.accessory.info==nil)then
			self.dataNeedRefresh=true
			do return end
		end
		if(self.unUsedAccessory==nil)then
			self.unUsedAccessory={}
		end
		if sData.data.accessory~=nil then
			if sData.data.accessory.m_exp then
				self.succinct_exp=sData.data.accessory.m_exp
			end
			if sData.data.accessory.m_level then
				self.succinct_level=sData.data.accessory.m_level
			end
		end
		local equipRefreshFlag=false
		for k,v in pairs(sData.data.accessory.info) do
			local aVo=accessoryVo:new()
			aVo:initWithData(v)
			aVo.id=k
			table.insert(self.abag,aVo)
            
            local partIDNum = aVo:getConfigData("part")
			local tankID="t"..aVo:getConfigData("tankID")
			local partID="p"..partIDNum
			if(self.equip[tankID]==nil or self.equip[tankID][partID]==nil)then
				self.unusedNeedRefresh=true
				if(self.unUsedAccessory[tankID]==nil)then
					self.unUsedAccessory[tankID]={}
				end
				if(self.unUsedAccessory[tankID][partID]==nil)then
					if(self.unusedNum==nil)then
						self.unusedNum=1
					else
						self.unusedNum=self.unusedNum+1
					end
					if self:checkPartUnlock(partIDNum) == true then
						if(self.unusedNum2==nil)then
							self.unusedNum2=1
						else
							self.unusedNum2=self.unusedNum2+1
						end
					end
					self.unUsedAccessory[tankID][partID]=aVo
					equipRefreshFlag=true
				end
			end
			--发送刷屏消息
			local quality=aVo:getConfigData("quality")
			if(quality==3 or quality==4)then
				-- local fullname=getlocal("accessory_quality_"..quality,{getlocal(aVo:getConfigData("name"))})
				--chatVoApi:sendSystemMessage(getlocal("accessory_chat_msg_1",{playerVoApi:getPlayerName(),fullname}))
                local fullname={key="accessory_quality_"..quality,param={key=aVo:getConfigData("name"),param={}}}
                local message={key="accessory_chat_msg_1",param={G_getShowNameForGm(playerVoApi:getUid(),playerVoApi:getPlayerName()),fullname}}
                chatVoApi:sendSystemMessage(message)
			end
		end
		local eventData={}
		if(equipRefreshFlag)then
			table.insert(eventData,4)
		end
		if(sData.data.accessory.fragment~=nil)then
			self.fbag=nil
			self.fbag={}
			require "luascript/script/game/gamemodel/accessory/accessoryFragmentVo"
            for k,v in pairs(sData.data.accessory.fragment) do
				local fVo=accessoryFragmentVo:new()
				fVo:initWithData({id=k,num=v})
				table.insert(self.fbag,fVo)
			end
		end
		self:sort()
		table.insert(eventData,1)
		table.insert(eventData,2)

		-- 更新本地数据
		self:setDataInLocal()

		eventDispatcher:dispatchEvent("accessory.data.refresh",{type=eventData})
		if(self.composeCallback~=nil)then
			self.composeCallback()
			self.composeCallback=nil
		end
	end
	socketHelper:composeAccessory(id,useMulti,onRequestEnd)
end

--出售配件
--param type: 1是单个出售, 2是批量出售
--param param: type=1的时候是配件ID, eg: a8668064; type=2的时候是一个品质table, eg: {1,2}
function accessoryVoApi:sellAccessory(type,param,callback)
	self.sellAccessoryCallback=callback
	local function onRequestEnd(fn,data)
		local ret,sData=base:checkServerData(data)
		if(ret~=true or sData.data.accessory==nil)then
			self.dataNeedRefresh=true
			do return end
		end
		if sData.data.accessory~=nil then
			if sData.data.accessory.m_exp then
				self.succinct_exp=sData.data.accessory.m_exp
			end
			if sData.data.accessory.m_level then
				self.succinct_level=sData.data.accessory.m_level
			end
		end
		local award=FormatItem(sData.data.reward) or {}
		for k,v in pairs(award) do
			G_addPlayerAward(v.type,v.key,v.id,v.num)
		end

		self.unUsedAccessory={}
		self.unusedNum=0
		self.unusedNum2=0
		self.unusedNeedRefresh=true
		local eventData={}
		if(sData.data.accessory.info~=nil)then
			self.abag=nil
			self.abag={}
			for k,v in pairs(sData.data.accessory.info) do
				local aVo=accessoryVo:new()
				aVo:initWithData(v)
				aVo.id=k
				table.insert(self.abag,aVo)
                
                local partIDNum = aVo:getConfigData("part")
				local tankID="t"..aVo:getConfigData("tankID")
				local partID="p"..partIDNum
				if(self.equip[tankID]==nil or self.equip[tankID][partID]==nil)then
					if(self.unUsedAccessory[tankID]==nil)then
						self.unUsedAccessory[tankID]={}
					end
					if(self.unUsedAccessory[tankID][partID]==nil)then
						self.unusedNum=self.unusedNum+1
						if self:checkPartUnlock(partIDNum) == true then
							self.unusedNum2=self.unusedNum2+1
						end
						self.unUsedAccessory[tankID][partID]=aVo
					end
				end
			end
			self:sort(1)
			table.insert(eventData,1)

			-- 更新本地数据
			self:setDataInLocal()
		end
		table.insert(eventData,4)
		local getReward={}
		if(sData.data.reward~=nil and sData.data.reward.u~=nil and sData.data.reward.u.gold~=nil)then
			getReward.resource=sData.data.reward.u.gold
		end
		local oldProps={}
		for k,v in pairs(self.props) do
			oldProps[k]=v
		end
		if(sData.data.accessory.props~=nil)then
			self.props={}
			for k,v in pairs(sData.data.accessory.props) do
				self.props[k]=tonumber(v)
			end
			table.insert(eventData,3)
		end
		for k,v in pairs(self.props) do
			if(oldProps[k]~=nil)then
				local add=v - oldProps[k]
				if(add>0)then
					getReward[k]=add
				end
			else
				getReward[k]=v
			end
		end
		eventDispatcher:dispatchEvent("accessory.data.refresh",{type=eventData})
		if(self.sellAccessoryCallback~=nil)then
			self.sellAccessoryCallback(getReward)
			self.sellAccessoryCallback=nil
		end
	end
	socketHelper:sellAccessory(type,param,onRequestEnd)
end

--出售碎片
--param type: 1是单个出售, 2是批量出售
--param param: type=1的时候是碎片ID, eg: f1; type=2的时候是一个品质table, eg: {1,2}
function accessoryVoApi:sellFragment(type,param,callback)
	self.sellFragmentCallback=callback
	local function onRequestEnd(fn,data)
		local ret,sData=base:checkServerData(data)
		if(ret~=true or sData.data.accessory==nil)then
			self.dataNeedRefresh=true
			do return end
		end
		if sData.data.accessory~=nil then
			if sData.data.accessory.m_exp then
				self.succinct_exp=sData.data.accessory.m_exp
			end
			if sData.data.accessory.m_level then
				self.succinct_level=sData.data.accessory.m_level
			end
		end
		local eventData={}
		if(sData.data.accessory.fragment~=nil)then
			self.fbag=nil
			self.fbag={}
			require "luascript/script/game/gamemodel/accessory/accessoryFragmentVo"
            for k,v in pairs(sData.data.accessory.fragment) do
				local fVo=accessoryFragmentVo:new()
				fVo:initWithData({id=k,num=v})
				table.insert(self.fbag,fVo)
			end

			-- 更新本地数据
			self:setDataInLocal()

			self:sort(2)
			table.insert(eventData,2)
		end
		local oldProps={}
		for k,v in pairs(self.props) do
			oldProps[k]=v
		end
		if(sData.data.accessory.props~=nil)then
			self.props={}
			for k,v in pairs(sData.data.accessory.props) do
				self.props[k]=tonumber(v)
			end
			table.insert(eventData,3)
		end
		local getReward={}
		for k,v in pairs(self.props) do
			if(oldProps[k]~=nil)then
				local add=v - oldProps[k]
				if(add>0)then
					getReward[k]=add
				end
			else
				getReward[k]=v
			end
		end
		eventDispatcher:dispatchEvent("accessory.data.refresh",{type=eventData})
		if(self.sellFragmentCallback~=nil)then
			self.sellFragmentCallback(getReward)
			self.sellFragmentCallback=nil
		end
	end
	socketHelper:sellAccessoryFragment(type,param,onRequestEnd)
end

--穿配件
--param id: 要穿的配件ID; callback: 回调函数
function accessoryVoApi:ware(id,callback)
	self.wareCallback=callback
	self.wareItemID=id
	local function onRequestEnd(fn,data)
		local ret,sData=base:checkServerData(data)
		if(ret~=true)then
			self.dataNeedRefresh=true
			do return end
		end
		local wareItem
		for k,v in pairs(self.abag) do
			if(v.id==self.wareItemID)then
				wareItem=v
				table.remove(self.abag,k)
				break
			end
		end

		if sData.data.accessory~=nil then
			if sData.data.accessory.m_exp then
				self.succinct_exp=sData.data.accessory.m_exp
			end
			if sData.data.accessory.m_level then
				self.succinct_level=sData.data.accessory.m_level
			end
		end
		--如果有返回数据里面有info, 那说明是替换穿着的配件, 否则就是穿上配件, 这时候需要把未穿戴的配件数目减1
		if(sData.data.accessory.info~=nil)then
			for k,v in pairs(sData.data.accessory.info) do
				local aVo=accessoryVo:new()
				aVo:initWithData(v)
				aVo.id=k
				table.insert(self.abag,aVo)
			end
		else
			if(wareItem~=nil)then
				local tankID="t"..wareItem:getConfigData("tankID")
				local partID="p"..wareItem:getConfigData("part")
				if(self.unUsedAccessory~=nil and self.unUsedAccessory[tankID]~=nil and self.unUsedAccessory[tankID][partID]~=nil)then
					self.unUsedAccessory[tankID][partID]=nil
				end
			end
			if(self.unusedNum~=nil and self.unusedNum>0)then
				self.unusedNum=self.unusedNum-1
			end
			if(self.unusedNum2~=nil and self.unusedNum2>0)then
				self.unusedNum2=self.unusedNum2-1
			end
			self.unusedNeedRefresh=true
		end
		if(sData.data.accessory.used~=nil)then
			self.equip={t1={},t2={},t3={},t4={}}
			for tid,tank in pairs(sData.data.accessory.used) do
				self.equip[tid]={}
				for part,acc in pairs(tank) do
					local aVo=accessoryVo:new()
					aVo:initWithData(acc)
					self.equip[tid][part]=aVo
				end
			end
			G_sendGerEvent("e1012")
			if chapterTaskVoApi then
		        chapterTaskVoApi:addTaskProgressByType("jq33")
		    end
		end
		if(sData.data.newfc~=nil)then
			playerVoApi:setValue("fc",tonumber(sData.data.newfc))
		end
		self:sort(1)

		-- 更新本地数据
		self:setDataInLocal()

		eventDispatcher:dispatchEvent("accessory.data.refresh",{type={1,4}})
		if chapterTaskVoApi then
			chapterTaskVoApi:addTaskProgressByType("jq17")
			chapterTaskVoApi:addTaskProgressByType("jq18")
		end
		if(self.wareCallback~=nil)then
			self.wareCallback(sData.data)
			self.wareCallback=nil
		end
	end
	socketHelper:wareAccessory(id,onRequestEnd)
end

--脱配件
function accessoryVoApi:takeOff(tank,part,callback)
	self.takeoffCallback=callback
	local function onRequestEnd(fn,data)
		local ret,sData=base:checkServerData(data)
		if(ret~=true)then
			self.dataNeedRefresh=true
			do return end
		end

		if sData.data.accessory~=nil then
			if sData.data.accessory.m_exp then
				self.succinct_exp=sData.data.accessory.m_exp
			end
			if sData.data.accessory.m_level then
				self.succinct_level=sData.data.accessory.m_level
			end
		end
		if(sData.data.accessory.info~=nil)then
			for k,v in pairs(sData.data.accessory.info) do
				local aVo=accessoryVo:new()
				aVo:initWithData(v)
				aVo.id=k
				table.insert(self.abag,aVo)
				if(self.unusedNum~=nil)then
					self.unusedNum=self.unusedNum+1
				else
					self.unusedNum=1
				end
                
                local partIDNum = aVo:getConfigData("part")
				local tankID="t"..aVo:getConfigData("tankID")
				local partID="p"..partIDNum

				if self:checkPartUnlock(partIDNum) == true then
					if(self.unusedNum2~=nil)then
						self.unusedNum2=self.unusedNum2+1
					else
						self.unusedNum2=1
					end
				end
				if(self.unUsedAccessory==nil)then
					self.unUsedAccessory={}
				end
				if(self.unUsedAccessory[tankID]==nil)then
					self.unUsedAccessory[tankID]={}
				end
				if(self.unUsedAccessory[tankID][partID]==nil)then
					self.unUsedAccessory[tankID][partID]=aVo
				end
			end
			self.unusedNeedRefresh=true
		end
		self.equip["t"..tank]["p"..part]=nil
		self:sort(1)
		-- 更新本地数据
		self:setDataInLocal()

		eventDispatcher:dispatchEvent("accessory.data.refresh",{type={1,4}})
		if chapterTaskVoApi then
			chapterTaskVoApi:addTaskProgressByType("jq17")
			chapterTaskVoApi:addTaskProgressByType("jq18")
		end
		if(self.takeoffCallback~=nil)then
			self.takeoffCallback(data)
			self.takeoffCallback=nil
		end
	end
	socketHelper:takeoffAccessory("t"..tank,"p"..part,onRequestEnd)
end

--绑定
--param tankID,partID: 只能绑定装备的配件, 参数是配件的位置
--param callback: 绑定回调
function accessoryVoApi:bind(tankID,partID,callback)
	local function onRequestEnd(fn,data)
		local ret,sData=base:checkServerData(data)
		if(ret~=true)then
			self.dataNeedRefresh=true
			do return end
		end
		if(sData.data.accessory.used~=nil)then
			self.equip={t1={},t2={},t3={},t4={}}
			for tid,tank in pairs(sData.data.accessory.used) do
				self.equip[tid]={}
				for part,acc in pairs(tank) do
					local aVo=accessoryVo:new()
					aVo:initWithData(acc)
					self.equip[tid][part]=aVo
				end
			end
			-- 更新本地数据
			self:setDataInLocal()
			eventDispatcher:dispatchEvent("accessory.data.refresh",{type={4}})
		end
		if(callback)then
			callback()
		end
	end
	socketHelper:accessoryBind("t"..tankID,"p"..partID,onRequestEnd)
end

--获得某种坦克身上的四种属性加成值
--param tankID: 1,2,4,8
--return {100,100,2000,2000}
function accessoryVoApi:getTankAttAdd(tankID)
	local accessoryTankID
	local result={0,0,0,0,0,0,0,0,0,0,0,0,0,0}
	if(tankID==4 or tankID=="4")then
		accessoryTankID=3
	elseif(tankID==8 or tankID=="8")then
		accessoryTankID=4
	else
		accessoryTankID=tankID
	end
	if(self.equip~=nil and self.equip["t"..accessoryTankID]~=nil)then
		for k,v in pairs(self.equip["t"..accessoryTankID]) do
			local att=v:getAttWithSuccinct(true) -- 此参数true代表配件需要计算反应堆的共享配件等级
			for k1,v1 in pairs(att) do
				result[k1]=result[k1]+v1
			end
		end
	end
	return result
end

-- 当使用道具获得新的配件或者配件碎片时，需要出刷新本地存储的配件数据
function accessoryVoApi:refreshLocalData(data)
	local dataTb = self:formatLocalData()
	local localFBag
	local localAbag
	local localUnUsedAccessory
	local localEquipList

	if dataTb ~= nil then
		if dataTb.abag then
			localAbag = dataTb.abag
		end

		if dataTb.equip then
			localEquipList = dataTb.equip
		end

		if dataTb.fbag then
			localFBag = dataTb.fbag
		end

		if dataTb.unUsedAccessory then
			localUnUsedAccessory = dataTb.unUsedAccessory
		end
	end

	if data.fragment then -- 碎片
		for k,v in pairs(data.fragment) do
			local has=false
			for k1,v1 in pairs(localFBag) do
				if(v1.id==k)then
					v1.num=v1.num+v
					has=true

					break
				end
			end
			if(has==false)then
				require "luascript/script/game/gamemodel/accessory/accessoryFragmentVo"
                local fVo=accessoryFragmentVo:new()
				fVo:initWithData({id=k,num=v})
				table.insert(localFBag,fVo)
			end
		end
	end

	if data.info~=nil then -- 配件
		for k,v in pairs(data.info) do
			local aVo=accessoryVo:new()
			aVo:initWithData(v)
			aVo.id=k
			table.insert(localAbag,aVo)
			local partIDNum = aVo:getConfigData("part")
			local tankID="t"..aVo:getConfigData("tankID")
			local partID="p"..partIDNum
			if(localEquipList[tankID]==nil or localEquipList[tankID][partID]==nil)then
				if(localUnUsedAccessory[tankID]==nil)then
					localUnUsedAccessory[tankID]={}
				end
				if(localUnUsedAccessory[tankID][partID]==nil)then
					localUnUsedAccessory[tankID][partID]=aVo
				end
			end
		end
	end

	-- 更新本地数据
	self:setDataInLocal({fbag=localFBag, abag=localAbag, equip=localEquipList, unUsedAccessory=localUnUsedAccessory})
end

--添加新配件, 碎片或者道具
--param data: 与list接口的格式相同, 有info, fragment和prop, 不过全都是差量
function accessoryVoApi:addNewData(data)
	self:refreshLocalData(data)

	--如果数据需要刷新，那么就只发送刷屏消息，不做其他操作
	if(self.dataNeedRefresh)then
		if(data.fragment~=nil)then
			require "luascript/script/game/gamemodel/accessory/accessoryFragmentVo"
            for k,v in pairs(data.fragment) do
				local fVo=accessoryFragmentVo:new()
				fVo:initWithData({id=k,num=v})
				--发送刷屏消息
				-- local quality=fVo:getConfigData("quality")
				-- if(quality==3 or quality==4)then
				-- 	local fullname={key="accessory_quality_"..quality,param={key=fVo:getConfigData("name"),param={}}}
				-- 	local message={key="accessory_chat_msg_1",param={playerVoApi:getPlayerName(),fullname}}
    --             	chatVoApi:sendSystemMessage(message)
				-- end
				fVo=nil
			end
		end
		if(data.info~=nil)then
			for k,v in pairs(data.info) do
				local aVo=accessoryVo:new()
				aVo:initWithData(v)
				aVo.id=k
				--发送刷屏消息
				local quality=aVo:getConfigData("quality")
				if(quality==3 or quality==4)then
					-- local fullname=getlocal("accessory_quality_"..quality,{getlocal(aVo:getConfigData("name"))})
					-- chatVoApi:sendSystemMessage(getlocal("accessory_chat_msg_1",{playerVoApi:getPlayerName(),fullname}))
					local fullname={key="accessory_quality_"..quality,param={key=aVo:getConfigData("name"),param={}}}
					local message={key="accessory_chat_msg_1",param={G_getShowNameForGm(playerVoApi:getUid(),playerVoApi:getPlayerName()),fullname}}
                	chatVoApi:sendSystemMessage(message)
				end
			end
		end
		do return end
	end
	local eventData={}
	if(data.fragment~=nil and self.fbag~=nil)then
		for k,v in pairs(data.fragment) do
			local has=false
			for k1,v1 in pairs(self.fbag) do
				if(v1.id==k)then
					v1.num=v1.num+v
					has=true
					-- --发送刷屏消息
					-- local quality=v1:getConfigData("quality")
					-- if(quality==3 or quality==4)then
					-- 	local fullname={key="accessory_quality_"..quality,param={key=v1:getConfigData("name"),param={}}}
					-- 	local message={key="accessory_chat_msg_1",param={playerVoApi:getPlayerName(),fullname}}
     --            		chatVoApi:sendSystemMessage(message)
					-- end
					break
				end
			end
			if(has==false)then
				require "luascript/script/game/gamemodel/accessory/accessoryFragmentVo"
                local fVo=accessoryFragmentVo:new()
				fVo:initWithData({id=k,num=v})
				table.insert(self.fbag,fVo)
				-- --发送刷屏消息
				-- local quality=fVo:getConfigData("quality")
				-- if(quality==3 or quality==4)then
				-- 	local fullname={key="accessory_quality_"..quality,param={key=fVo:getConfigData("name"),param={}}}
				-- 	local message={key="accessory_chat_msg_1",param={playerVoApi:getPlayerName(),fullname}}
    --             	chatVoApi:sendSystemMessage(message)
				-- end
			end
		end
		self:sort(2)
		table.insert(eventData,2)
	end
	if(data.props~=nil and self.props~=nil)then
		for k,v in pairs(data.props) do
			if(self.props[k]==nil)then
				self.props[k]=0
			end
			self.props[k]=self.props[k]+tonumber(v)
		end
		table.insert(eventData,3)
	end
	if(self.unUsedAccessory==nil)then
		self.unUsedAccessory={}
	end
	if(data.info~=nil and self.abag~=nil)then
		local equipRefreshFlag=false
		for k,v in pairs(data.info) do
			local aVo=accessoryVo:new()
			aVo:initWithData(v)
			aVo.id=k
			table.insert(self.abag,aVo)
			local partIDNum = aVo:getConfigData("part")
			local tankID="t"..aVo:getConfigData("tankID")
			local partID="p"..partIDNum
			if(self.equip[tankID]==nil or self.equip[tankID][partID]==nil)then
				self.unusedNeedRefresh=true
				if(self.unUsedAccessory[tankID]==nil)then
					self.unUsedAccessory[tankID]={}
				end
				if(self.unUsedAccessory[tankID][partID]==nil)then
					self.unusedNeedRefresh=true
					equipRefreshFlag=true
					if(self.unusedNum==nil)then
						self.unusedNum=1
					else
						self.unusedNum=self.unusedNum+1
					end
					if self:checkPartUnlock(partIDNum) == true then
                        if(self.unusedNum2==nil)then
							self.unusedNum2=1
						else
							self.unusedNum2=self.unusedNum2+1
						end
					end
					self.unUsedAccessory[tankID][partID]=aVo
				end
			end

			--发送刷屏消息
			local quality=aVo:getConfigData("quality")
			if(quality==3 or quality==4)then
				-- local fullname=getlocal("accessory_quality_"..quality,{getlocal(aVo:getConfigData("name"))})
				-- chatVoApi:sendSystemMessage(getlocal("accessory_chat_msg_1",{playerVoApi:getPlayerName(),fullname}))
				local fullname={key="accessory_quality_"..quality,param={key=aVo:getConfigData("name"),param={}}}
				local message={key="accessory_chat_msg_1",param={G_getShowNameForGm(playerVoApi:getUid(),playerVoApi:getPlayerName()),fullname}}
                chatVoApi:sendSystemMessage(message)
			end
		end
		if(equipRefreshFlag)then
			table.insert(eventData,4)
		end
		self:sort(1)
		table.insert(eventData,4)
		eventDispatcher:dispatchEvent("accessory.data.refresh",{type=eventData})
	end
end

--是否有强化5级或以上的配件，钢铁之心活动用
function accessoryVoApi:getAccessoryMaxLevel()
	local maxLevel=0
	if self.abag then
		for k,v in pairs(self.abag) do
			if v and v.lv then
				if maxLevel<v.lv then
					maxLevel=v.lv
				end
			end
		end
	end
	if self.equip then
		for k,v in pairs(self.equip) do
			if v then
				for m,n in pairs(v) do
					if n and n.lv then
						if maxLevel<n.lv then
							maxLevel=n.lv
						end
					end
				end
			end
		end
	end
	return maxLevel
end


--精英关卡数据
--精英关卡配置
function accessoryVoApi:getEChallengeCfg()
	local echallengeCfg={}
	local ecMaxUnlock=playerVoApi:getMaxLvByKey("unlockEliteChallenge")
	require "luascript/script/config/gameconfig/eliteChallengeCfg"
	if ecMaxUnlock and tonumber(ecMaxUnlock) then
        for k,v in pairs(eliteChallengeCfg) do
			if k=="challenge" then
				for m,n in pairs(v) do
					local id=(tonumber(m) or tonumber(RemoveFirstChar(m)))
					if id<=tonumber(ecMaxUnlock) then
						if echallengeCfg[k]==nil then
							echallengeCfg[k]={}
						end
						echallengeCfg[k][m]=n
					end
				end
			else
				echallengeCfg[k]=v
			end
		end
	else
		echallengeCfg=eliteChallengeCfg
	end
	return echallengeCfg
end
--关卡详细配置
function accessoryVoApi:getECCfg()
	local echallengeCfg=self:getEChallengeCfg()
	return echallengeCfg.challenge
end

function accessoryVoApi:getFlag()
	return self.flag
end
function accessoryVoApi:setFlag(flag)
	self.flag=flag
end

function accessoryVoApi:getAbagLeftNum()
	return self.abagLeftNum
end
function accessoryVoApi:setAbagLeftNum(abagLeftNum)
	if abagLeftNum then
		self.abagLeftNum=abagLeftNum
	else
		self.abagLeftNum=self.abagLeftNum-1
		if self.abagLeftNum<=0 then
			self.abagLeftNum=0
		end
	end
end
function accessoryVoApi:getFbagLeftNum()
	return self.fbagLeftNum
end
function accessoryVoApi:setFbagLeftNum(fbagLeftNum)
	if fbagLeftNum then
		self.fbagLeftNum=fbagLeftNum
	else
		self.fbagLeftNum=self.fbagLeftNum-1
		if self.fbagLeftNum<=0 then
			self.fbagLeftNum=0
		end
	end
end

function accessoryVoApi:getECVo()
	if self.ecVo==nil then
		require "luascript/script/game/gamemodel/accessory/eliteChallengeVo"
        self.ecVo=eliteChallengeVo:new()
		self.ecVo:updateData({})
	end
	return self.ecVo
end

--初始化关卡
function accessoryVoApi:formatECData(data)
	if data then
		if data.echallenge then
			if self.ecVo==nil then
				require "luascript/script/game/gamemodel/accessory/eliteChallengeVo"
                self.ecVo=eliteChallengeVo:new()
			end
			self.ecVo:updateData(data.echallenge)
			self.isInitEC=true
		end
		if data.space then
			self.abagLeftNum=data.space[1] or 0
			self.fbagLeftNum=data.space[2] or 0
		end
	end
end

--今日是否重置过
function accessoryVoApi:isToday()
	local ecVo=self:getECVo()
	if ecVo then
		local lastTs=ecVo.lastResetTime or 0 --上一次重置时间
		return G_isToday(lastTs)
	end
	return true
end

--今日最大重置次数
function accessoryVoApi:getResetMaxNum()
	local cfg=self:getEChallengeCfg()
    local resetTab=cfg.resetNum
    local vipLevel=playerVoApi:getVipLevel()
    local maxResetNum=resetTab[vipLevel+1]
    return maxResetNum
end

--今日已经重置次数
function accessoryVoApi:getUsedResetNum()
	local ecVo=self:getECVo()
	local usedResetNum=ecVo.resetnum or 0 --已重置次数
	local lastTs=ecVo.lastResetTime or 0 --上一次重置时间
	if G_isToday(lastTs)==false then
		usedResetNum=0
	end
	return usedResetNum
end
--今日剩余重置次数
function accessoryVoApi:getLeftResetNum()
	local usedResetNum=self:getUsedResetNum() --已重置次数
    local maxResetNum=self:getResetMaxNum()
	local resetNum=maxResetNum-usedResetNum
    return resetNum
end

--是否能攻打关卡
function accessoryVoApi:isUnlock(id)
	if id then
		local ecCfg=self:getECCfg()
		local needLv=ecCfg["s"..id].unlockLv
		local playerLv=playerVoApi:getPlayerLevel()
		local ecVo=self:getECVo()
		if playerLv>=needLv then
			local completeId=SizeOfTable(ecVo.info) --之前已经打通关的关卡id
			local unlockId=completeId+1
			if unlockId>SizeOfTable(ecCfg) then
				unlockId=SizeOfTable(ecCfg)
			end
			if unlockId>=id then
				return true
			end
		end
	end
	return false
end
--第一次扫荡需要消耗能量,能量是否足够
function accessoryVoApi:energyIsEnough()
	local usedResetNum=self:getUsedResetNum()
	local energy=playerVoApi:getEnergy()
	if usedResetNum==0 then
		if energy>0 then
			return true
		end
	else
		return true
	end
	return false
end
--已经击杀的关卡
function accessoryVoApi:getDailykill()
	local ecVo=self:getECVo()
	local dailykill={}
	local lastTs=ecVo.lastResetTime or 0 --上一次重置时间
	if G_isToday(lastTs)==true then
		dailykill=ecVo.dailykill or {}
	end
	return dailykill
end
--是否已经击杀关卡
function accessoryVoApi:isKill(id)
	local isKill=false
	if id then
		local dailykill=accessoryVoApi:getDailykill()
		for k,v in pairs(dailykill) do
			local key=(tonumber(k) or tonumber(RemoveFirstChar(k)))
			if key and key==tonumber(id) and tonumber(v)==1 then
				isKill=true
			end
		end
	end
	return isKill
end
--是否能攻打关卡 0：可以，1：能量不足，2：仓库不足，3：关卡已经被击杀，4：关卡未解锁，5.没有数据id
function accessoryVoApi:canAttack(id)
	local canAttack=5
	if id then
		canAttack=0
		-- local ecVo=self:getECVo()
		local isKill=self:isKill(id)
		local isUnlock=self:isUnlock(id)
		if isUnlock==false then
			canAttack=4
		elseif isKill==true then
			canAttack=3
		elseif self:bagIsFull(id)==false then
			canAttack=2
		elseif self:energyIsEnough()==false then
			canAttack=1
		end
	end
	return canAttack
end

function accessoryVoApi:setECNum(ecNum)
	self.ecNum=ecNum
end
--可以攻击的关卡数量
function accessoryVoApi:getLeftECNum()
	local ecCfg=accessoryVoApi:getECCfg()
	local leftNum=0
	if self.isInitEC==true then
		local dailykill=accessoryVoApi:getDailykill()
		for k,v in pairs(ecCfg) do
			local id=(tonumber(k) or tonumber(RemoveFirstChar(k)))
			if dailykill and dailykill[k] and dailykill[k]==1 then
			else
				if self:isUnlock(id) then 
					leftNum=leftNum+1
				end
			end
		end
		if leftNum>SizeOfTable(ecCfg) then
			leftNum=SizeOfTable(ecCfg)
		end
	else
		leftNum=self.ecNum
	end
	return leftNum
end
--未通关的3星关卡
function accessoryVoApi:getLeft3Star()
	local left3Star={}
	local ecVo=self:getECVo()
	local dailykill=accessoryVoApi:getDailykill()
	for k,v in pairs(ecVo.info) do
		if v and v==3 then
			if dailykill and dailykill["s"..k] and dailykill["s"..k]==1 then
			else
				table.insert(left3Star,k)
			end
		end
	end
	return left3Star
end
--是否能扫荡关卡 0：可以，1：vip等级不够，2：没有剩余的3星关卡，3：仓库不足，4：能量不足
function accessoryVoApi:canRaid()
	local canRaid=0
	local needVipLevel=0
	local vipPrivilegeSwitch=base.vipPrivilegeSwitch or {}
	local vipRelatedCfg=playerCfg.vipRelatedCfg or {}
   	local raidEliteChallenge=vipRelatedCfg.raidEliteChallenge or {}
    --精英副本扫荡
	if vipPrivilegeSwitch and vipPrivilegeSwitch.vec==1 and raidEliteChallenge and raidEliteChallenge[1] then
		-- local cfg=accessoryVoApi:getEChallengeCfg()
		local vipLevel=playerVoApi:getVipLevel()
		local left3Star=self:getLeft3Star()
		needVipLevel=raidEliteChallenge[1] or 0
		if vipLevel<needVipLevel then
			canRaid=1
		elseif SizeOfTable(left3Star)<=0 then
			canRaid=2
		elseif self:bagIsFull()==false then
			canRaid=3
		elseif self:energyIsEnough()==false then
			canRaid=4
		end
	else
		canRaid=5
	end
    return canRaid,needVipLevel
end
--判断仓库空间是否足够
function accessoryVoApi:bagIsFull(id)
	local cfg=accessoryVoApi:getECCfg()
	local leftABagNum=self:getABagLeftGrid()
	local leftFBagNum=self:getFBagLeftGrid()
	local aDropMaxNum=0
	local fDropTypeMaxNum=0
	if id then	--攻击，某一关卡
		local ecCfg=cfg["s"..id]
		if ecCfg then
			aDropMaxNum=ecCfg.aDropMaxNum
			fDropTypeMaxNum=ecCfg.fDropTypeMaxNum
		end
		if (leftABagNum and leftABagNum-aDropMaxNum<0) or (leftFBagNum and leftFBagNum-fDropTypeMaxNum<0) then
        	return false
        end
	else --扫荡
		local left3Star=self:getLeft3Star()
		for k,v in pairs(left3Star) do
			local ecCfg=cfg["s"..v]
			if ecCfg then
				aDropMaxNum=ecCfg.aDropMaxNum
				fDropTypeMaxNum=ecCfg.fDropTypeMaxNum
			end
			if (leftABagNum and leftABagNum-aDropMaxNum<0) or (leftFBagNum and leftFBagNum-fDropTypeMaxNum<0) then
	        	return false
	        end
		end
	end
	return true
end
--关卡是否掉落碎片 1:蓝色 2:蓝色和紫色  
function accessoryVoApi:dropFragment(id)
	if id>=12 then
		return 2
	elseif id>=7 then
		return 1
	end
	return 0
end
--重置关卡数据
function accessoryVoApi:resetData(lastTime)
	local ecVo=self:getECVo()
	ecVo.dailykill={}
	ecVo.resetnum=ecVo.resetnum+1
	if lastTime then
		ecVo.lastResetTime=lastTime
	else
		ecVo.lastResetTime=base.serverTime
	end
end
--隔日重置关卡数据
function accessoryVoApi:resetECData()
	local ecVo=self:getECVo()
	ecVo.dailykill={}
	ecVo.resetnum=0
	ecVo.lastResetTime=base.serverTime
end
--攻击关卡更新数据
function accessoryVoApi:attackUpdate(id,star)
	if id and star then
		local ecVo=self:getECVo()
		if ecVo.info then
			if ecVo.info[id]==nil or (ecVo.info[id] and ecVo.info[id]<star) then
				if (ecVo.info[id] and ecVo.info[id]<star) then
					local diffStar=star-ecVo.info[id]
					ecVo.totalStar=ecVo.totalStar+diffStar
				end
				ecVo.info[id]=star
			end
		end
		ecVo.dailykill["s"..id]=1
	end
end
--扫荡关卡更新数据
function accessoryVoApi:raidUpdate(raidReward)
	local left3Star=self:getLeft3Star()
	local ecVo=self:getECVo()
	local usedResetNum=self:getUsedResetNum()
	local energy=playerVoApi:getEnergy()

	local raidNum=0
	if raidReward then
		raidNum=SizeOfTable(raidReward)
	end
	local isFull=false
	local eIsEnough=true
	local rewardTab={}
	for k,v in pairs(raidReward) do
		local key=(tonumber(k) or tonumber(RemoveFirstChar(k)))
		if tonumber(v) and tonumber(v)<0 then
			isFull=true
			raidNum=raidNum-1
		else
			if v and type(v)=="table" then
				local awardTab=FormatItem(v)
	            if awardTab and SizeOfTable(awardTab)>0 then
	                for m,n in pairs(awardTab) do
	                    G_addPlayerAward(n.type,n.key,n.id,n.num)
	                end
	            end 
	            table.insert(rewardTab,{id=key,awardTab=awardTab})
	            ecVo.dailykill[k]=1
	        end
        end
	end	
	local function sortAsc(a, b)
		if a and b and a.id and b.id then
			return a.id < b.id
		end
	end
	table.sort(rewardTab,sortAsc)

	if usedResetNum==0 then
		if energy>0 then
			if energy>=raidNum then
				playerVoApi:setValue("energy",energy-raidNum)

				if energy==raidNum and raidNum<SizeOfTable(left3Star) then
					eIsEnough=false
				end
			else
				playerVoApi:setValue("energy",0)
			end
			if(playerVoApi:getPlayerEnergycd()==0)then
				playerVoApi:setValue("energycd",raidNum*1800)
			end
		end
	end
	return rewardTab,eIsEnough,isFull
end


--关卡掉落描述
function accessoryVoApi:eChallengeTipStr(ecId)
	local ecCfg=self:getECCfg()
	local propbonus=ecCfg["s"..ecId].propbonus
	local dropData=propbonus[3]
	
	local aData={{},{},{},{}}
	local fData={{},{},{},{}}
	local pData={}
	
	for k,v in pairs(dropData) do
		if v and v[1] then
			local id=Split(v[1],"_")[2]
			if id then
				local eType=string.sub(id,1,1)
				if eType then
					if eType=="a" then
						local aCfg=accessoryCfg.aCfg[id]
						local quality=tonumber(aCfg.quality)
						local tankType=tonumber(aCfg.tankID)
						aData[quality][tankType]=tankType
					elseif eType=="f" then
						local fCfg=accessoryCfg.fragmentCfg[id]
						local quality=tonumber(fCfg.quality)
						local output=fCfg.output
						if output and output~="" then
							local aCfg=accessoryCfg.aCfg[output]
							local tankType=tonumber(aCfg.tankID)
							fData[quality][tankType]=tankType
						end
					elseif eType=="p" then
						local pid=(tonumber(id) or tonumber(RemoveFirstChar(id)))
						pData[pid]=id
					end
				end
			
			end

		end
	end
	local tipStrData={fData,aData,pData}
	return tipStrData
end

--根据品阶获得颜色
function accessoryVoApi:getColorByQuality(quality)
	local color=G_attributeColor
	if quality then
	    if tonumber(quality)==1 then
	        color=G_PropertyColor18
	    elseif tonumber(quality)==2 then
	        color=G_PropertyColor19
	    elseif tonumber(quality)==3 then
	        color=G_PropertyColor20
	    elseif tonumber(quality)==4 then
	        color=G_PropertyColor21
	    end
	end
    return color
end

--获取用户所拥有的所有材料道具的数目
function accessoryVoApi:getPropNums()
	for pid,cfg in pairs(accessoryCfg.propCfg) do
		if(self.props[pid]==nil)then
			self.props[pid]=0
		end
	end
	return self.props
end

function accessoryVoApi:changePropNums(pid,num)
	if self.props and self.props[pid] then
		self.props[pid] = self.props[pid] + num
	end
end

--获取强化符的数目
function accessoryVoApi:getUpgradeProp()
	return self.props["p6"] or 0
end

--获取拥有的精炼保级符的数目
function accessoryVoApi:getSmeltProp()
	return self.props["p5"] or 0
end

--获取熔炼核心的数目
function accessoryVoApi:getEvolutionProp()
	return self.props["p7"] or 0
end

--获取用户所拥有的用于商店兑换道具的数目
--return 一个table, table的key是道具的id, value是数目
function accessoryVoApi:getShopPropNum()
	local shopProps={}
	for i=8,10 do
		local pid="p"..i
		if(self.props[pid])then
			shopProps[pid]=self.props[pid]
		else
			shopProps[pid]=0
		end
	end
	return shopProps
end

-- 改变晶体的值
function accessoryVoApi:setShopPropNum(propNum)
	self.props.p8=propNum[1]
	self.props.p9=propNum[2]
	self.props.p10=propNum[3]
	eventDispatcher:dispatchEvent("accessory.data.refresh",{type={3}})
end

--vip 强化成功几率增加
function accessoryVoApi:getVipUpgradeAddRate()
	local addRate=0
	local vipPrivilegeSwitch=base.vipPrivilegeSwitch
	if vipPrivilegeSwitch and vipPrivilegeSwitch.vea==1 and playerCfg.vipForEquipStrengthenRate then
		local vipLevel=playerVoApi:getVipLevel()
		addRate=playerCfg.vipForEquipStrengthenRate[vipLevel+1]
	end
	return addRate
end

--根据等级获取该等级解锁到第几号配件位
--param lv: 玩家的等级
--return 一个数字, 玩家解锁到的最大配件位 (0~8, 0表示没有一个配件位都没有解锁)
function accessoryVoApi:getUnlockPartByLv(lv)
	local partLength=#accessoryCfg.partUnlockLv
	local partID
	for i=1,partLength do
		if(accessoryCfg.partUnlockLv[i]>lv)then
			partID=i-1
			break
		end
	end
	if(partID==nil)then
		partID=partLength
	end
	return partID
end

--获取当前版本开放的科技个数
function accessoryVoApi:getUnlockTechNum()
	return 4
end

--科技技能能达到的最大等级
function accessoryVoApi:getTechSkillMaxLv()
	return tonumber(playerVoApi:getMaxLvByKey("unlockAccTechSkillLv"))
end

--科技能达到的最大等级
function accessoryVoApi:getTechMaxLv()
	return tonumber(playerVoApi:getMaxLvByKey("unlockAccTechUpgradeLv"))
end

--配件突破
--param tankID,partID: 要突破的配件部位
function accessoryVoApi:evolution(tankID,partID,callback,stayLv)
	local costGems=0
	local aVo1
	if(tankID~=nil and partID~=nil)then
		if(self.equip~=nil and self.equip["t"..tankID]~=nil)then
			aVo1=self.equip["t"..tankID]["p"..partID]
			if stayLv and stayLv==1 then
				costGems=self:stayLvCostGems(aVo1.rank,aVo1) or 0
			end
		end
	end
	local function onRequestEnd(fn,data)
		local ret,sData=base:checkServerData(data)
		if(ret~=true or sData.data.accessory==nil)then
			self.dataNeedRefresh=true
			do return end
		end
		if costGems and costGems>0 then
			playerVoApi:setGems(playerVoApi:getGems() - costGems)
		end
		if sData.data.accessory~=nil then
			if sData.data.accessory.m_exp then
				self.succinct_exp=sData.data.accessory.m_exp
			end
			if sData.data.accessory.m_level then
				self.succinct_level=sData.data.accessory.m_level
			end
		end
		if(sData.data.accessory.props~=nil)then
			self.props={}
			for k,v in pairs(sData.data.accessory.props) do
				self.props[k]=tonumber(v)
			end
		end
		if(sData.data.accessory.fragment~=nil)then
			self.fbag=nil
			self.fbag={}
			require "luascript/script/game/gamemodel/accessory/accessoryFragmentVo"
            for k,v in pairs(sData.data.accessory.fragment) do
				local fVo=accessoryFragmentVo:new()
				fVo:initWithData({id=k,num=v})
				table.insert(self.fbag,fVo)
			end
			self:sort(2)
		end
		if(sData.data.accessory.used~=nil)then
			self.equip={t1={},t2={},t3={},t4={}}
			for tid,tank in pairs(sData.data.accessory.used) do
				for part,acc in pairs(tank) do
					local aVo=accessoryVo:new()
					aVo:initWithData(acc)
					self.equip[tid][part]=aVo
				end
			end
		end
		if(sData.data.reward)then
			local reward=FormatItem(sData.data.reward)
			for k,v in pairs(reward) do
				G_addPlayerAward(v.type,v.key,v.id,v.num)
			end
		end

		-- 更新本地数据
		self:setDataInLocal()

		eventDispatcher:dispatchEvent("accessory.data.refresh",{type={2,3,4}})
		if chapterTaskVoApi then
			chapterTaskVoApi:addTaskProgressByType("jq18")
		end
		if(callback~=nil)then
			callback()
		end
	end
	socketHelper:accessoryEvolution("t"..tankID,"p"..partID,onRequestEnd,stayLv)
end

--配件商店兑换
--param id: 要兑换的商品ID
function accessoryVoApi:buy(id,callback,buyNum)
	local function onRequestEnd(fn,data)
		local ret,sData=base:checkServerData(data)
		if(ret~=true or sData.data.accessory==nil)then
			self.dataNeedRefresh=true
			do return end
		end
		if sData.data.accessory~=nil then
			if sData.data.accessory.m_exp then
				self.succinct_exp=sData.data.accessory.m_exp
			end
			if sData.data.accessory.m_level then
				self.succinct_level=sData.data.accessory.m_level
			end
		end
		local eventData={}
		if(sData.data.accessory.info~=nil)then
			self.abag=nil
			self.abag={}
			for k,v in pairs(sData.data.accessory.info) do
				local aVo=accessoryVo:new()
				aVo:initWithData(v)
				aVo.id=k
				table.insert(self.abag,aVo)
                
                local partIDNum = aVo:getConfigData("part")
				local tankID="t"..aVo:getConfigData("tankID")
				local partID="p"..partIDNum
				if(self.equip[tankID]==nil or self.equip[tankID][partID]==nil)then
					if(self.unUsedAccessory[tankID]==nil)then
						self.unUsedAccessory[tankID]={}
					end
					if(self.unUsedAccessory[tankID][partID]==nil)then
						self.unusedNum=self.unusedNum+1
						if self:checkPartUnlock(partIDNum) == true then
							self.unusedNum2=self.unusedNum2+1
						end
						self.unUsedAccessory[tankID][partID]=aVo
					end
				end
			end
			self:sort(1)
			table.insert(eventData,1)
		end
		if(sData.data.accessory.fragment~=nil)then
			self.fbag=nil
			self.fbag={}
			require "luascript/script/game/gamemodel/accessory/accessoryFragmentVo"
            for k,v in pairs(sData.data.accessory.fragment) do
				local fVo=accessoryFragmentVo:new()
				fVo:initWithData({id=k,num=v})
				table.insert(self.fbag,fVo)
			end
			self:sort(2)
			table.insert(eventData,2)
		end
		if(sData.data.accessory.props~=nil)then
			self.props={}
			for k,v in pairs(sData.data.accessory.props) do
				self.props[k]=tonumber(v)
			end
			table.insert(eventData,3)
		end
		local costGems=accessoryCfg.shopItems[id].gems * buyNum
		playerVoApi:setGems(playerVoApi:getGems() - costGems)
		--兑换的是高品质的玩意, 发聊天刷屏
		local rewardTb=FormatItem(accessoryCfg.shopItems[id].reward)
		for k,v in pairs(rewardTb) do
			if(v.type=="e")then
				if(v.eType=="a")then
					if(accessoryCfg.aCfg[v.id].quality>2)then
						local fullname={key="accessory_quality_"..accessoryCfg.aCfg[v.id].quality,param={key=accessoryCfg.aCfg[v.id].name,param={}}}
						local message={key="accessory_chat_msg_1",param={G_getShowNameForGm(playerVoApi:getUid(),playerVoApi:getPlayerName()),fullname}}
						chatVoApi:sendSystemMessage(message)
					end
				-- elseif(v.eType=="f")then
				-- 	if(accessoryCfg.fragmentCfg[v.id].quality>2)then
				-- 		local fullname={key="accessory_quality_"..accessoryCfg.fragmentCfg[v.id].quality,param={key=accessoryCfg.fragmentCfg[v.id].name,param={}}}
				-- 		local message={key="accessory_chat_msg_1",param={playerVoApi:getPlayerName(),fullname}}
				-- 		chatVoApi:sendSystemMessage(message)
				-- 	end
				end
			end
		end

		-- 更新本地数据
		self:setDataInLocal()

		eventDispatcher:dispatchEvent("accessory.data.refresh",{type=eventData})
		if(callback~=nil)then
			callback()
		end
	end
	socketHelper:accessoryBuy(id,onRequestEnd,buyNum)
end

--碎片批量合成
function accessoryVoApi:bulkCompose(callback)
	local leftGrid=self:getABagLeftGrid()
	if(leftGrid<=0)then
		return 1;
	end
	local idTb={};
	for k,fVo in pairs(self.fbag) do
		if(fVo:getConfigData("quality")<4 and fVo.num>=fVo:getConfigData("composeNum"))then
			local composeNum=math.floor(fVo.num/fVo:getConfigData("composeNum"))
			for i=1,composeNum do
				table.insert(idTb,fVo.id);
			end
		end
	end
	local length=#idTb
	if(length==0)then
		return 2;
	end
	if(length>leftGrid)then
		local tmp={}
		for i=1,leftGrid do
			tmp[i]=idTb[i]
		end
		idTb=tmp
	end
	local function onRequestEnd(fn,data)
		local ret,sData=base:checkServerData(data)
		if(ret~=true or sData.data.accessory==nil or sData.data.accessory.info==nil)then
			self.dataNeedRefresh=true
			do return end
		end
		if sData.data.accessory~=nil then
			if sData.data.accessory.m_exp then
				self.succinct_exp=sData.data.accessory.m_exp
			end
			if sData.data.accessory.m_level then
				self.succinct_level=sData.data.accessory.m_level
			end
		end
		if(self.unUsedAccessory==nil)then
			self.unUsedAccessory={}
		end
		local equipRefreshFlag=false
		for k,v in pairs(sData.data.accessory.info) do
			local aVo=accessoryVo:new()
			aVo:initWithData(v)
			aVo.id=k
			table.insert(self.abag,aVo)
            local partIDNum = aVo:getConfigData("part")
			local tankID="t"..aVo:getConfigData("tankID")
			local partID="p"..partIDNum
			if(self.equip[tankID]==nil or self.equip[tankID][partID]==nil)then
				self.unusedNeedRefresh=true
				if(self.unUsedAccessory[tankID]==nil)then
					self.unUsedAccessory[tankID]={}
				end
				if(self.unUsedAccessory[tankID][partID]==nil)then
					if(self.unusedNum==nil)then
						self.unusedNum=1
					else
						self.unusedNum=self.unusedNum+1
					end
					if self:checkPartUnlock(partIDNum) == true then
						if(self.unusedNum2==nil)then
							self.unusedNum2=1
						else
							self.unusedNum2=self.unusedNum2+1
						end
					end
					self.unUsedAccessory[tankID][partID]=aVo
					equipRefreshFlag=true
				end
			end
			--发送刷屏消息
			local quality=aVo:getConfigData("quality")
			if(quality==3 or quality==4)then
                local fullname={key="accessory_quality_"..quality,param={key=aVo:getConfigData("name"),param={}}}
                local message={key="accessory_chat_msg_1",param={G_getShowNameForGm(playerVoApi:getUid(),playerVoApi:getPlayerName()),fullname}}
                chatVoApi:sendSystemMessage(message)
			end
		end
		local eventData={}
		if(equipRefreshFlag)then
			table.insert(eventData,4)
		end
		if(sData.data.accessory.fragment~=nil)then
			self.fbag=nil
			self.fbag={}
			require "luascript/script/game/gamemodel/accessory/accessoryFragmentVo"
            for k,v in pairs(sData.data.accessory.fragment) do
				local fVo=accessoryFragmentVo:new()
				fVo:initWithData({id=k,num=v})
				table.insert(self.fbag,fVo)
			end
		end
		self:sort()
		table.insert(eventData,1)
		table.insert(eventData,2)

		-- 更新本地数据
		self:setDataInLocal()

		eventDispatcher:dispatchEvent("accessory.data.refresh",{type=eventData})
		if(callback)then
			callback()
		end
	end
	socketHelper:accessoryBulkCompose(idTb,onRequestEnd)
	return 0
end

--科技升级
--param tankID,partID: 进行升级操作的配件部位
--param techID: 要升级哪个科技
function accessoryVoApi:techUpgrade(tankID,partID,techID,callback)
	local function onRequestEnd(fn,data)
		local ret,sData=base:checkServerData(data)
		if(ret~=true or sData.data.accessory==nil)then
			self.dataNeedRefresh=true
			do return end
		end
		local aVo=accessoryVoApi:getAccessoryByPart(tankID,partID)
		local props=accessoryVoApi:getTechChangeProp(aVo,techID)
		for k,v in pairs(props) do
			if(v.type=="p")then
				local id=(tonumber(v.key) or tonumber(RemoveFirstChar(v.key)))
				bagVoApi:useItemNumId(id,v.num)
			end
		end		
		local eventData={}
		if(sData.data.accessory.used~=nil)then
			self.equip={t1={},t2={},t3={},t4={}}
			for tid,tank in pairs(sData.data.accessory.used) do
				self.equip[tid]={}
				for part,acc in pairs(tank) do
					local aVo=accessoryVo:new()
					aVo:initWithData(acc)
					self.equip[tid][part]=aVo
				end
			end
			table.insert(eventData,4)
		end
		if(sData.data.accessory.fragment~=nil)then
			self.fbag=nil
			self.fbag={}
			for k,v in pairs(sData.data.accessory.fragment) do
				local fVo=accessoryFragmentVo:new()
				fVo:initWithData({id=k,num=v})
				table.insert(self.fbag,fVo)
			end
			table.insert(eventData,2)
		end
		if(sData.data.accessory.props~=nil)then
			self.props={}
			for k,v in pairs(sData.data.accessory.props) do
				self.props[k]=tonumber(v)
			end
			table.insert(eventData,3)
		end

		-- 更新本地数据
		self:setDataInLocal()

		eventDispatcher:dispatchEvent("accessory.data.refresh",{type=eventData})
		if(callback)then
			callback()
		end
	end
	socketHelper:accessoryTechUpgrade("t"..tankID,"p"..partID,techID,onRequestEnd)
end

--科技更换
--param tankID,partID: 进行更换操作的配件部位
--param techID: 要更换到哪个科技
function accessoryVoApi:techChange(tankID,partID,techID,callback)
	local function onRequestEnd(fn,data)
		local ret,sData=base:checkServerData(data)
		if(ret~=true or sData.data.accessory==nil)then
			self.dataNeedRefresh=true
			do return end
		end
		local aVo=accessoryVoApi:getAccessoryByPart(tankID,partID)
		local props=accessoryVoApi:getTechChangeProp(aVo,techID)
		for k,v in pairs(props) do
			if(v.type=="p")then
				local id=(tonumber(v.key) or tonumber(RemoveFirstChar(v.key)))
				bagVoApi:useItemNumId(id,v.num)
			end
		end		
		local eventData={}
		if(sData.data.accessory.used~=nil)then
			self.equip={t1={},t2={},t3={},t4={}}
			for tid,tank in pairs(sData.data.accessory.used) do
				self.equip[tid]={}
				for part,acc in pairs(tank) do
					local aVo=accessoryVo:new()
					aVo:initWithData(acc)
					self.equip[tid][part]=aVo
				end
			end
			table.insert(eventData,4)
		end
		if(sData.data.accessory.fragment~=nil)then
			self.fbag=nil
			self.fbag={}
			for k,v in pairs(sData.data.accessory.fragment) do
				local fVo=accessoryFragmentVo:new()
				fVo:initWithData({id=k,num=v})
				table.insert(self.fbag,fVo)
			end
			table.insert(eventData,2)
		end
		if(sData.data.accessory.props~=nil)then
			self.props={}
			for k,v in pairs(sData.data.accessory.props) do
				self.props[k]=tonumber(v)
			end
			table.insert(eventData,3)
		end

		-- 更新本地数据
		self:setDataInLocal()

		eventDispatcher:dispatchEvent("accessory.data.refresh",{type=eventData})
		if(callback)then
			callback()
		end
	end
	socketHelper:accessoryTechChange("t"..tankID,"p"..partID,techID,onRequestEnd)
end

function accessoryVoApi:succinctIsOpen()
	if accessoryCfg.unLockPart==8 and playerVoApi:getPlayerLevel()>=50 and base.succinct==1 then
		return true
	end
	return false
end

function accessoryVoApi:switchIsOpen()
	if accessoryCfg.unLockPart==8 and base.alien==1 and base.succinct==1 then
		return true
	end
	return false
end

-- 检查某一配件的数量（身上和背包）
function accessoryVoApi:checkAccesoryNum(type)
	local num=0
	for k,v in pairs(self.abag) do
		if tostring(v.type)==tostring(type) then
			num=num+1
		end
	end
	for k,v in pairs(self.equip) do
		for kk,vv in pairs(v) do
			if tostring(vv.type)==tostring(type) then
				num=num+1
			end
		end
	end
	return num
end

-- 选择赠送好友配件页面
function accessoryVoApi:showSelectAccessoryDialog(layerNum,selectFriendTb)
  

    local function callback()

		require "luascript/script/game/scene/gamedialog/activityAndNote/acSendAccessorySmallDialog"
		local sd=acSendAccessorySmallDialog:new(layerNum + 1,selectFriendTb)
		local dialog= sd:init()
		-- dialog:setPosition(G_VisibleSizeWidth/2, G_VisibleSizeHeight/2)
		-- sceneGame:addChild(dialog,layerNum + 1)

	end
	if(self.dataNeedRefresh==true)then
		self:refreshData(callback)
	else
		callback()
	end
end

function accessoryVoApi:sendAccessory(fuid,id,callback)
	self.sendAccessoryCallback=callback
	local function onRequestEnd(fn,data)
		local ret,sData=base:checkServerData(data)
		if(ret~=true or sData.data.accessory==nil)then
			self.dataNeedRefresh=true
			do return end
		end
		if sData.data.accessory~=nil then
			if sData.data.accessory.m_exp then
				self.succinct_exp=sData.data.accessory.m_exp
			end
			if sData.data.accessory.m_level then
				self.succinct_level=sData.data.accessory.m_level
			end
		end
		local award=FormatItem(sData.data.reward) or {}
		for k,v in pairs(award) do
			G_addPlayerAward(v.type,v.key,v.id,v.num)
		end

		self.unUsedAccessory={}
		self.unusedNum=0
		self.unusedNum2=0
		self.unusedNeedRefresh=true
		local eventData={}
		if(sData.data.accessory.info~=nil)then
			self.abag=nil
			self.abag={}
			for k,v in pairs(sData.data.accessory.info) do
				local aVo=accessoryVo:new()
				aVo:initWithData(v)
				aVo.id=k
				table.insert(self.abag,aVo)
                local partIDNum = aVo:getConfigData("part")
				local tankID="t"..aVo:getConfigData("tankID")
				local partID="p"..partIDNum
				if(self.equip[tankID]==nil or self.equip[tankID][partID]==nil)then
					if(self.unUsedAccessory[tankID]==nil)then
						self.unUsedAccessory[tankID]={}
					end
					if(self.unUsedAccessory[tankID][partID]==nil)then
						self.unusedNum=self.unusedNum+1
						if self:checkPartUnlock(partIDNum)==true then
							self.unusedNum2=self.unusedNum2+1
						end
						self.unUsedAccessory[tankID][partID]=aVo
					end
				end
			end
			-- 更新本地数据
			self:setDataInLocal()

			self:sort(1)
			table.insert(eventData,1)
		end
		table.insert(eventData,4)
		local getReward={}
		if(sData.data.reward~=nil and sData.data.reward.u~=nil and sData.data.reward.u.gold~=nil)then
			getReward.resource=sData.data.reward.u.gold
		end
		local oldProps={}
		for pid,num in pairs(self.props) do
			oldProps[pid]=num
		end
		if(sData.data.accessory.props~=nil)then
			self.props={}
			for k,v in pairs(sData.data.accessory.props) do
				self.props[k]=tonumber(v)
			end
			table.insert(eventData,3)
		end
		for k,v in pairs(self.props) do
			if(oldProps[k]~=nil)then
				local add=v-oldProps[k]
				if(add>0)then
					getReward[k]=add
				end
			else
				getReward[k]=v
			end
		end
		eventDispatcher:dispatchEvent("accessory.data.refresh",{type=eventData})
		if(self.sendAccessoryCallback~=nil)then
			self.sendAccessoryCallback(getReward)
			self.sendAccessoryCallback=nil
		end
	end
	socketHelper:acPeijianhuzengSendAccessory(fuid,id,onRequestEnd)
end

-- 得到配件，无强化，改造等级
function accessoryVoApi:getAccesoryWithoutJiagong()
	local aData=self:getAccessoryBag()
	local sbData = {}
	local qualityTb=accessoryCfg.qualityTb
	if aData==nil then
		aData={}
	end
	local num = SizeOfTable(aData)
	for i=1,num do
		local aVo = aData[i]
		local flag
		if aVo.lv>0 or aVo.rank>0 then
			flag=false
		else
			flag=true
		end
		if flag then
			local gsadd = aVo:getGsAdd()
			if gsadd~=0 then
				flag=false
			end
		end
		if flag then
			local quality = aVo:getConfigData("quality")
			for k,v in pairs(qualityTb) do
				if quality==v then
					table.insert(sbData,aVo)
					break
				end
			end
		end
	end
	return sbData
end

--配件道具合成新道具
--param pid: 道具ID
--param count: 要合成的数目
function accessoryVoApi:composeProp(pid,count,callback)
	local function onRequestEnd(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true then
			if sData and sData.data and sData.data.accessory then
				if(sData.data.accessory.props~=nil)then
					self.props={}
					for k,v in pairs(sData.data.accessory.props) do
						self.props[k]=tonumber(v)
					end
					eventDispatcher:dispatchEvent("accessory.data.refresh",{type={3}})
				end
				if(callback~=nil)then
					callback()
				end
			end
		end
	end
	socketHelper:accessoryComposeProp(count,onRequestEnd)
end

--检测某个部位的配件是否可以绑定
--param partID,tankID: 部位
--return 0: 可以绑定
--return 1: 该部位没有配件
--return 2: 不是紫色以上的配件不能绑定
--return 3: 背包中有品质更高或者更强的配件（更强的概念：同品质下判断改造等级，同改造下判断强化等级）
--return 4: 该位置的配件已经绑定了
--return 5: 功能没开
function accessoryVoApi:checkCanBind(tankID,partID)
	if(base.accessoryBind~=1)then
		return 5
	end
	local tankID="t"..tankID
	local partID="p"..partID
	if(self.equip[tankID]==nil or self.equip[tankID][partID]==nil)then
		return 1
	end
	local aVo=self.equip[tankID][partID]
	--紫色或以上配件可以绑定
	if(aVo:getConfigData("quality")<3)then
		return 2
	end
	for k,v in pairs(self.abag) do
		if(v:getConfigData("tankID")==tankID and v:getConfigData("part")==partID)then
			if(v:getConfigData("quality")>aVo:getConfigData("quality"))then
				return 3
			elseif(v:getConfigData("quality")==aVo:getConfigData("quality") and v:getGS()>aVo:getGS())then
				return 3
			end
		end
	end
	if(aVo.bind==1)then
		return 4
	end
	return 0
end

-- 配件强化是否满级
function accessoryVoApi:strengIsFull()
	local playerLv = playerVoApi:getPlayerLevel()
	local maxLv = playerVoApi:getMaxLvByKey("roleMaxLevel")
	if playerLv<maxLv then
		return false
	end
	for i=1,4 do
		for j=1,accessoryCfg.unLockPart do
			local subVo=accessoryVoApi:getAccessoryByPart(i,j)
			if subVo==nil or subVo.lv<playerLv then
				return false
			end
		end
	end
	return true
end

-- 显示配件仓库
function accessoryVoApi:showBagDialog(layerNum)
	require "luascript/script/game/scene/gamedialog/accessory/new/accessoryBagDialogNew"
	local td=accessoryBagDialog:new()
	local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),{},nil,nil,getlocal("accessory_title_3"),true,layerNum)
	sceneGame:addChild(dialog,layerNum)
end

-- 筛选选择类型的面板
function accessoryVoApi:showFiltSelectTypeDialog(layerNum,callback,aType,data,defaultType)
	require "luascript/script/game/scene/gamedialog/accessory/new/accessoryFiltSelectTypeDialogNew"
	local smallDialog=accessoryFiltSelectTypeDialog:new(callback,aType,data,defaultType)
	smallDialog:init(layerNum)
	return smallDialog
end

-- 获取当前配件的精炼激活集合
function accessoryVoApi:getPurifyExtraAtt(acVo)
	local totalBonus={}
	local succinct=acVo:getSuccinct()
	local refineId=acVo:getConfigData("refineId")
	if(refineId and refineId>0)then
		local bounsAtt = succinctCfg.bounsAtt[refineId]
		for i=1,4 do
			local flag=false
			for k,v in pairs(bounsAtt[i][1]) do
				if(i==2)then
					if(succinct[1]>=v)then
						flag=true
					end
				elseif(i==1)then
					if(succinct[2]>=v)then
						flag=true
					end
				else
					if(succinct[i]>=v)then
						flag=true
					end
				end
			end
			if(flag)then
				for k,v in pairs(bounsAtt[i][2]) do
					if(totalBonus[k])then
						totalBonus[k]=totalBonus[k] + v
					else
						totalBonus[k]=v
					end
				end
			end
		end
	end
	return totalBonus
end

-- 显示配件兑换
function accessoryVoApi:showExchangeDialog(layerNum)
	if base.mergedShopSwitch == 1 then
		local td = allShopVoApi:showAllPropDialog(layerNum,"accessory")
    else
		require "luascript/script/game/scene/gamedialog/accessory/new/accessoryExchangeDialogNew"
		local td=accessoryExchangeDialog:new()
		local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),{},nil,nil,getlocal("code_gift"),true,layerNum)
		sceneGame:addChild(dialog,layerNum)
	end
end

-- 显示配件精炼 当前解锁的buff
function accessoryVoApi:showPurifyBuffSmallDialog(layerNum,data)
	require "luascript/script/game/scene/gamedialog/accessory/new/accessoryPurifyBuffSmallDialogNew"
	local smallDialog=accessoryPurifyBuffSmallDialog:new()
	smallDialog:init(layerNum,data)
	return smallDialog
end


--配件获取精炼的最大等级
function accessoryVoApi:getSmeltMaxRank(quality)
	local maxRank=0
	local maxRankCfg=accessoryCfg.smeltMaxRank
	if maxRankCfg and type(maxRankCfg)=="table" and quality and maxRankCfg[quality] then
		maxRank=tonumber(maxRankCfg[quality]) or 0
	elseif maxRankCfg and (type(maxRankCfg)=="number" or type(maxRankCfg)=="string") then
		maxRank=tonumber(maxRankCfg) or 0
	end
	return maxRank
end

--配件橙色突破成红色时，保留改造等级需要花费金币
function accessoryVoApi:stayLvCostGems(rank,vo)
	local costGems=0
	local cfg = nil
	if accessoryCfg.smeltMoney and vo and vo.type then
		local aCfg = accessoryCfg.aCfg[vo.type]
		if aCfg.quality then
			cfg = accessoryCfg.smeltMoney[aCfg.quality]
		end
	end
    if cfg and rank and rank>0 and cfg[rank] then
    	costGems=cfg[rank] or 0
    end
    return costGems
end


-- 检查某一配件，相同部位，其品阶相同或更高的配件数量（身上和背包）
function accessoryVoApi:checkHigherQualityNum(type)
	local num=0
	if type~=nil and accessoryCfg.aCfg and accessoryCfg.aCfg[type] then
		local accCfg=accessoryCfg.aCfg[type]
		local tankID="t"..accCfg.tankID
		local partID="p"..accCfg.part
		local quality=accCfg.quality
		for k,v in pairs(self.abag) do	
			local tankID1="t"..v:getConfigData("tankID")
			local partID1="p"..v:getConfigData("part")
			local quality1=v:getConfigData("quality")
			if tankID1==tankID and partID1==partID and tonumber(quality1)>=tonumber(quality) then
				num=num+1
			end
		end
		for k,v in pairs(self.equip) do
			for kk,vv in pairs(v) do
				local tankID2="t"..vv:getConfigData("tankID")
				local partID2="p"..vv:getConfigData("part")
				local quality2=vv:getConfigData("quality")
				if tankID2==tankID and partID2==partID and tonumber(quality2)>=tonumber(quality) then
					num=num+1
				end
			end
		end
	end
	return num
end


--是否能突破到5阶红色配件
function accessoryVoApi:isUpgradeQualityRed()
	if base.accessoryBind==1 and base.redAcc==1 then
		return true
	else
		return false
	end
end


--显示突破提示小面板
function accessoryVoApi:showEvolutionTipsDialog(layerNum,subTitle,content)
	require "luascript/script/game/scene/gamedialog/accessory/accessoryEvolutionTipsDialog"
	local smallDialog=accessoryEvolutionTipsDialog:new()
	smallDialog:init(layerNum,subTitle,content)
	return smallDialog
end

function accessoryVoApi:getMaxQuality()
	if base.redAcc == 1 then
	   return accessoryCfg.maxQuality
	end
	return 4 
end

function accessoryVoApi:getBagNumForItem(item)
	local eType=string.sub(item.equipId,1,1)
	if eType=="f" then
        local accessoryTb=self:getFragmentBag() or {}
        for k,v in pairs(accessoryTb) do
			if(v.id==item.equipId)then
				return v.num
			end
		end
    elseif eType=="p" then
    elseif eType=="a" then
    end
    return 0
end

function accessoryVoApi:getAccNameByTankAndPart(tankID,partID)
	local name = ""
	for k,v in pairs(accessoryCfg.aCfg) do
		if v.tankID==tankID and v.part==partID then
			name = getlocal(v.name)
			do break end
		end
	end
	return name
end

function accessoryVoApi:getHigherLevelNums(lv)
    local num = 0
	if self.equip then
		for k,v in pairs(self.equip) do
			if v then
				for m,n in pairs(v) do
					if n and n.lv >= lv then
						num = num+1
					end
				end
			end
		end
	end

    return num
end

--获得品质>=quality的配件的拥有数量
function accessoryVoApi:getHigherQualityNums(quality)
    local num = 0
	if self.equip then
		for k,v in pairs(self.equip) do
			if v then
				for m,n in pairs(v) do
					if n and n:getConfigData("quality") >= quality then
						num = num+1
					end
				end
			end
		end
	end
    return num
end

--获得品质等于quality的配件的拥有数量
function accessoryVoApi:getQualityNums(quality, tankID)
    local num = 0
	if self.equip then
		if tankID then
			local list = self.equip["t"..tankID]
			if list then
				for m,n in pairs(list) do
					if n and n:getConfigData("quality") == quality then
						num = num + 1
					end
				end
			end
		else
			for k,v in pairs(self.equip) do
				if v then
					for m,n in pairs(v) do
						if n and n:getConfigData("quality") == quality then
							num = num + 1
						end
					end
				end
			end
		end
	end
    return num
end

--获取某特定配件的拥有数量
function accessoryVoApi:getAccNums(type,onlyBag)
	local result = 0
	if onlyBag == true then
		for k, v in pairs(self.abag) do
			if v:getType() == type then
				result = result + 1
			end
		end
	end
	return result
end

-- 获取配件仓库内某个碎片的数量
-- item为FormatItem格式化获得的
function accessoryVoApi:getFragmentBagNum(item)
	local num = 0
	if item and item.type == "e" and item.eType == "f" then
		local accessoryTb=self:getFragmentBag() or {}
	    for k,v in pairs(accessoryTb) do
			if(v.id==item.key)then
				num = v.num
				do break end
			end
		end
	end
	return num
end

-- 增加配件精炼次数所需道具
function accessoryVoApi:getPurifyAddTimesProp(flag)
	local bRet = nil
	local tmp = {"com","hig","gt"}
	local cfg = succinctCfg.limitUp
	if cfg then
		for k,v in pairs(cfg) do
			if v.type == tmp[flag] then
				bRet = v.prop
			end
		end
	end
	bRet = FormatItem(bRet,nil,true)
	return bRet[1]
end

-- 获取增加配件精炼道具可增加的次数
function accessoryVoApi:getPurifyTimesPropCanAddNum(flag)
	local item = self:getPurifyAddTimesProp(flag)
	local num = 0
	if item then
		local cfg = propCfg[item.key]
		if cfg.useGetSuccinct and cfg.useGetSuccinct.times then
			num = cfg.useGetSuccinct.times
		end
	end
	return num
end

-- 获取当前最大的精炼次数
-- flag: 1=普通 2=专家 3=大师
function accessoryVoApi:getPurifyTimesByFlag(flag)
	local cfgMaxNum = succinctCfg.limit[flag]
	local tmpData = self.succinct_addLimit
	local bRet = cfgMaxNum + 0
	if tmpData and tmpData.t and G_isToday(tmpData.t+86400/2)==true then -- 是今天使用的
		if flag == 1 then
			bRet = bRet + tmpData.com or 0
		elseif flag == 2 then
			bRet = bRet + tmpData.hig or 0
		else
			bRet = bRet + tmpData.gt or 0
		end
	end
	return bRet
end

-- 使用道具
function accessoryVoApi:requestAddPurifyTimes(item,callBack)
    local function onRequestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            self:updateAccData(sData,callBack)
        end
    end
    socketHelper:useProc(item.id,nil,onRequestCallBack)
end


-- 配件材料道具的数据结构
function accessoryVoApi:getPropFormatData(id)
	local pid = "p"..id
	local num=accessoryVoApi:getPropNums()[pid]
	local prop = {id=pid,num=num}
	return prop
end

-- 检测配件是否可以突破
function accessoryVoApi:checkCanEvolution(accVo)
	if self:isUpgradeQualityRed() == false then
		return false
	end
	if accVo and accVo:getConfigData("quality") then
		local quality = accVo:getConfigData("quality")
		if quality >= 4 and quality < self:getMaxQuality() then
			return true
		end
	end
	return false
end