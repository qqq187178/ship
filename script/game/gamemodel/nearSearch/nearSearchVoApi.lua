-- 附近探索的数据接口
nearSearchVoApi={
    
	allNearInfoTb={}, -- 存储附近信息的table 服务器返回的
	
	rebelSearchCount = 0, -- 已经定位叛军海盗的次数
	initTime = 0, -- 初始化的时间戳

	require "luascript/script/config/gameconfig/nearSearchCfg"
}

function nearSearchVoApi:clear()
	if self.allNearInfoTb~=nil then
		for k,v in pairs(self.allNearInfoTb) do
			v = nil 
			self.allNearInfoTb[k] = nil
		end
		self.allNearInfoTb = {}
	end
	self.rebelSearchCount=0
	self.initTime = 0
end

function nearSearchVoApi:setTabIdx(dTb)
	if type(dTb) ~= "table" then
		return
	end
	local tbIdx = 0
    for k, v in pairs(dTb) do
        if type(dTb[k]) ~= "number" then
            dTb[k] = 1
        end
        if k > tbIdx then
            tbIdx = k
        end
    end
    for i = 1, tbIdx, 1 do
        if not dTb[i] then
            dTb[i] = 1
        end
    end
	G_setCache("newNearSearchTab",G_Json.encode(dTb))
end

function nearSearchVoApi:getTabIdx()
	if G_getCache("newNearSearchTab")=="" then
		local tempT = {}
		self:setTabIdx(tempT)
	end
	return G_Json.decode(G_getCache("newNearSearchTab"))
end

function nearSearchVoApi:getNearCount()
	if self.allNearInfoTb==nil then
		return 0
	end
	return SizeOfTable(self.allNearInfoTb)
end

-- 清楚附近信息table
function nearSearchVoApi:clearNearTb()
	if self.allNearInfoTb~=nil then
		for k,v in pairs(self.allNearInfoTb) do
			v = nil 
			self.allNearInfoTb[k] = nil
		end
		self.allNearInfoTb = {}
	end
end

function nearSearchVoApi:sortNearInfo(nearTb)

	local function sortFunc(a,b)
		if a.type==b.type then
			if a.level==b.level then
				return a.id>b.id
			else
				return a.level>b.level
			end
		else
			return a.type>b.type
		end
    end
    table.sort(nearTb,sortFunc)
end

-- 初始化附近信息table
function nearSearchVoApi:init(data)
	self:clearNearTb()
	if self.allNearInfoTb~=nil then
		for k,v in pairs(data) do
			if v~=nil then
				table.insert(self.allNearInfoTb,v)
			end
		end
		if self.allNearInfoTb~=nil and SizeOfTable(self.allNearInfoTb)>1 then
			nearSearchVoApi:sortNearInfo(self.allNearInfoTb)
		end
	end
end

-- 获取附近信息的table
function nearSearchVoApi:getNearInfoTb()
	return self.allNearInfoTb
end

-- 获取一条附近信息
function nearSearchVoApi:getNearInfoByIndex(index)
	if self.allNearInfoTb==nil then
		return nil
	end
	if index<1 or index>SizeOfTable(self.allNearInfoTb) then
		return nil
	end	
	return self.allNearInfoTb[index]
end

-- 请求附近信息
function nearSearchVoApi:requestNearInfo(callback)

	local function serverNearInfo(fn,data)
		local ret,sData = base:checkServerData(data)
		if ret==true then
			if sData.data~=nil and sData.data.near~=nil then
				self:init(sData.data.near)
				if sData.data.rebelcnt then
					self:setFuncUseCount(1,tonumber(sData.data.rebelcnt))
				end
				self.initTime = base.serverTime
			end
			callback()
		end
	end
	socketHelper:getNearInfo(serverNearInfo)
end

function nearSearchVoApi:openDialog(layer,layerNum,tabIdx)
	require "luascript/script/game/scene/gamedialog/nearSearch/newNearSearchDialog"
	local td = newNearSearchDialog:new()
	local dataTb = {}
	dataTb.tabIdx = tabIdx
	local initData = {layerNum = layerNum+1, titleStr = "", width = G_SW, height = 310, dataTb = dataTb, blackOpacity = 0}
	td:init(initData)
end

function nearSearchVoApi:openDialogOLD(layer,layerNum,tabIdx)
	require "luascript/script/game/scene/gamedialog/nearSearch/nearSearchDialog"
	local targetTabIdx = tabIdx or self:getLastTabIdx()
    local td=nearSearchDialog:new(targetTabIdx)
    local dialog=td:init(layerNum)
    layer:addChild(dialog,layerNum)
end

function nearSearchVoApi:setLastTabIdx(tabIdx)
	G_commonStringSave2("nearSerchLastTabIdx",tabIdx)
end

-- 获取上一次点击的tabIdx，存储在本地
function nearSearchVoApi:getLastTabIdx()
	local bRet = 1
	local valueStr = G_commonStringCheck2("nearSerchLastTabIdx")
	if valueStr and valueStr ~= "" then
		bRet = tonumber(valueStr) or 1
	end
	return bRet
end

-- 设置定位功能使用的次数
-- funcId:功能id
function nearSearchVoApi:setFuncUseCount(funcId,num)
	if funcId==1 then
		self.rebelSearchCount = num
	end
end

-- 获取定位功能使用的次数
-- funcId:功能id
function nearSearchVoApi:getFuncUseCount(funcId)
	if funcId==1 then
		return self.rebelSearchCount
	else
		return 0
	end
end

function nearSearchVoApi:tick()
	--print("nearSearchVoApi:tick()",self.initTime,G_isToday(self.initTime))
	if self.initTime>0 and G_isToday(self.initTime)==false then
		--print("nearSearchVoApi111111",self.initTime,G_isToday(self.initTime))
		self.initTime = base.serverTime+60
		self:setFuncUseCount(1,0)
		--print("nearSearchVoApi222222",self.initTime,G_isToday(self.initTime))
	end
end



