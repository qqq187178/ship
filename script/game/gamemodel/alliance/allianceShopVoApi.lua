allianceShopVoApi=
{
    require "luascript/script/game/gamemodel/alliance/allianceShopVo",
	data=allianceShopVo:new(),
	dialog=nil,
}

function allianceShopVoApi:showShopDialog(layerNum,initTab,addAccessPlist)
	if base.mergedShopSwitch == 1 then
        if initTab == nil then
			initTab = 1
		else
			initTab = initTab + 1
		end
		local td = allShopVoApi:showAllPropDialog(layerNum,"army",initTab)
		self.dialog=td
    else
	    if addAccessPlist == nil then
	    	addAccessPlist = true
	    end
		local function showDialog()
			if initTab == nil then
				initTab = 0
			end
		    require "luascript/script/game/scene/gamedialog/allianceDialog/allianceShopDialog"
			local td=allianceShopDialog:new(layerNum,initTab,addAccessPlist)
			local tbArr={getlocal("allianceShop_tab1"),getlocal("allianceShop_tab2")}
			if base.allianceDomainSwitch ==  1 then
				table.insert(tbArr,getlocal("allianceDomain_shop"))
			end
			local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tbArr,nil,nil,getlocal("allianceShop_title"),true,layerNum)
			self.dialog=td
			sceneGame:addChild(dialog,layerNum)
		end
		if base.allianceDomainSwitch==1 then
			local function showCallBack()
	            showDialog()
	        end
	        allianceDomainVoApi:initMemberData(showCallBack)
		else
			showDialog()
		end
	end
end

--异步获取个人商店的数据
--param callback: 回调函数
function allianceShopVoApi:getPShopData(callback)
	if(self.data==nil)then
		self.data=allianceShopVo:new()
	end
	local zeroTime=G_getWeeTs(base.serverTime)
	if(self.data.updatePTs>=zeroTime)then
		callback(self.data.pShopStatus)
	else
		local function onRequestEnd(fn,data)
			local ret,sData=base:checkServerData(data)
			if(ret==true)then
				self.data:initPersonalData(sData.data.alliancegetshop)
				if(callback~=nil)then
					callback(self.data.pShopStatus)
				end
			end
		end
		socketHelper:allianceShopGetData(1,onRequestEnd)
	end
end

--异步获取领地商店的数据
--param callback: 回调函数
function allianceShopVoApi:getDShopData(callback)
	if(self.data==nil)then
		self.data=allianceShopVo:new()
	end
	local zeroTime=G_getWeeTs(base.serverTime)
	if(self.data.updateDTs>=zeroTime)then
		callback(self.data.dShopStatus)
	else
		local function onRequestEnd(fn,data)
			local ret,sData=base:checkServerData(data)
			if(ret==true)then
				self.data:initDomainData(sData.data.alliancegetshop)
				if(callback~=nil)then
					callback(self.data.dShopStatus)
				end
			end
		end
		socketHelper:allianceShopGetData(3,onRequestEnd)
	end
end

--异步获取全军团珍品的数据
--param callback: 回调函数
function allianceShopVoApi:getAShopData(callback)
	if(self.data==nil)then
		self.data=allianceShopVo:new()
	end
	-- local zeroTime=G_getWeeTs(base.serverTime)
	-- --将刷新时间配置中的时分配置转换成时间戳
	-- local refreshTsTb={}
 --    require "luascript/script/config/gameconfig/allianceShopCfg"
	-- for k,v in pairs(allianceShopCfg.aShopRefreshTime) do
	-- 	refreshTsTb[k]=zeroTime+v[1]*3600+v[2]*60
	-- end
	-- local length=#refreshTsTb
	-- local recentRefreshTs
	-- --如果当前时间比最后一个刷新点还大，那就取最后一个刷新点
	-- if(base.serverTime>=refreshTsTb[length])then
	-- 	recentRefreshTs=refreshTsTb[length]
	-- else
	-- 	for i=1,length-1 do
	-- 		if(refreshTsTb[i]<=base.serverTime and refreshTsTb[i+1]>base.serverTime)then
	-- 			recentRefreshTs=refreshTsTb[i]
	-- 			break
	-- 		end
	-- 	end
	-- end
	-- if(false)then
	-- 	callback(self.data.aShopStatus)
	-- else
		local function onRequestEnd(fn,data)
			local ret,sData=base:checkServerData(data)
			if(ret==true)then
				self.data:initAllianceData(sData.data.alliancegetshop)
				if(callback~=nil)then
					callback(self.data.aShopStatus)
				end
			end
		end
		socketHelper:allianceShopGetData(2,onRequestEnd)
	-- end
end

--获取商店下次刷新的时间戳
--param type: 1为获取个人商店下次刷新的时间戳, 2为获取军团珍品刷新的时间戳
--return 一个时间戳
function allianceShopVoApi:getNextRefreshTime(type)
	local zeroTime=G_getWeeTs(base.serverTime)
	if(type==1 or type==3)then
		return zeroTime+86400
	else
		--将刷新时间配置中的时分配置转换成时间戳
		local refreshTsTb={}
        require "luascript/script/config/gameconfig/allianceShopCfg"
		for k,v in pairs(allianceShopCfg.aShopRefreshTime) do
			refreshTsTb[k]=zeroTime+v[1]*3600+v[2]*60
		end
		local length=#refreshTsTb
		--如果当前时间比最后一个刷新点还大，那就返回明天的第一个时间点
		if(base.serverTime>=refreshTsTb[length])then
			return refreshTsTb[1]+86400
		else
			for i=1,length-1 do
				if(refreshTsTb[i]<=base.serverTime and refreshTsTb[i+1]>base.serverTime)then
					return refreshTsTb[i+1]
				end
			end
		end
	end
end

--从军团商店购买物品
--param type: 类型, 1是购买个人商店中的物品, 2是购买全军团珍品中的物品  3 是购买领地商店中的物品
--param id: 要购买的商品的ID  e.g.: "i1"
--param index: 因为军团珍品有可能刷出两件相同的商品来，所以需要另外一个字段来区分一下
--param callback: 购买成功之后的回调函数
function allianceShopVoApi:buyItem(type,id,index,callback,num)
	local function onRequestEnd(fn,data)
		local ret,sData=base:checkServerData(data)
		if(ret==true)then
			self.data:buyItemSuccess(type,id,index,num)
			local cfg
            require "luascript/script/config/gameconfig/allianceShopCfg"
			if(type==1)then
				cfg=allianceShopCfg.pShopItems[id]
			elseif(type==2)then
				cfg=allianceShopCfg.aShopItems[id]
			elseif(type==3)then
				cfg=G_clone(allianceShopCfg.sShopItems[id])
				--海域商店公海币消耗降低x%（消耗类）
				local buffNum=G_addBuff("b29") or 0
				cfg.price=math.ceil(cfg.price*(1-buffNum))
			end
			if(type==3) then
				local current=allianceDomainVoApi:getMoney()
				current = current - cfg.price*num
	            allianceDomainVoApi:setMoney(current)
			else
				local useDonate=allianceMemberVoApi:getUseDonate(playerVoApi:getUid())
				useDonate=useDonate+cfg.price*num
				allianceMemberVoApi:setUseDonate(playerVoApi:getUid(),useDonate)
	            allianceVoApi:apointRefreshData(3)
	        end
			local award=FormatItem(cfg.reward) or {}
			local rdTb=G_clone(award)
			for k,v in pairs(rdTb) do
				v.num=v.num*num
			end
			for k,v in pairs(rdTb) do
				G_addPlayerAward(v.type,v.key,v.id,v.num,false,true)
			end
			G_showRewardTip(rdTb)
			if(callback)then
				callback()
			end
		else
			if(type==1)then
				self.data.updatePTs=0
			elseif(type==2)then
				self.data.updateATs=0
			elseif(type==3)then
				self.data.updateDTs=0
			end
		end
	end
	socketHelper:allianceShopBuyItem(type,id,index,onRequestEnd,num)
end

--有军团内的其他成员购买了商品, 后台推来的消息
function allianceShopVoApi:otherPlayerBuyItem(id,index)
	if(self.data and self.data.aShopStatus)then
		for k,v in pairs(self.data.aShopStatus) do
			if(v.id==id and v.index==index)then
				v.aNum=v.aNum+1
				break
			end
		end
	end
	if(self.dialog)then
		if self.dialog.refresh then
			self.dialog:refresh()
		elseif self.dialog.refreshArmy then
			self.dialog:refreshArmy()
		end
	end
end

function allianceShopVoApi:clear()
	self.data=nil
	self.dialog=nil
end