xxlFightSceneVoApi={}

function xxlFightSceneVoApi:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    
    nc.isMoving=false
    return nc
end

function xxlFightSceneVoApi:checkIsOver()
	-- local allXcTb=xxlCellVoApi:getXcCellTb()
 -- 	if #allXcTb>2 then
 --        xxlCellVoApi:xcCellTb(allXcTb)
	-- else
		if xxlCellMag:ins().touchState=="over" then
			xxlFightSceneMag:ins():fightOver()
		else
			self:oneOver()
		end
	-- end
end

function xxlFightSceneVoApi:oneOver()
	local num=0
	local allNum=xxlMonsterMag:ins():getStbLen()
	local function overFun()
		num=num+1
		print(num,"..sdfds.f...",allNum)
        if num==allNum then
			self:checkAllDie()
        	-- 回合结束更新士兵状态
			xxlSoliderMag:ins():hhOver()
	        eventDispatcher:removeEventListener("xxlMonsterAttEvet",overFun)
	        if xxlCellMag:ins().touchState=="over" then
				xxlFightSceneMag:ins():fightOver()
			else
		        -- 解锁地图操作
		        xxlCellVoApi:exOver()
			end
	    end
	end
	eventDispatcher:addEventListener("xxlMonsterAttEvet",overFun)
	-- 回合结束更新怪物状态
	xxlMonsterMag:ins():hhOver()

	self:saveDataHandler()
end

function xxlFightSceneVoApi:saveDataHandler()
	local tb={}
    tb.chapterLv=xxlMag:ins():getCurChapter()+1
    tb.itemTb=xxlMag:ins():getItemTb()

    local mVoTb={}
    local mTb=xxlMonsterMag:ins():getMTb()
    for k,v in pairs(mTb) do
        mVoTb[k]={hp=v.vo.hp, lp=v.vo.lp, id=v.vo.id, hhNum=v.hhNum}
    end
    tb.monster=G_Json.encode(mVoTb)

    local sVoTb={}
    local sTb=xxlSoliderMag:ins():getSTb()
    for k,v in pairs(sTb) do
        sVoTb[k]={hp=v.vo.hp, lp=v.vo.lp, id=v.vo.id}
    end
    tb.soliderTb=G_Json.encode(sVoTb)

    local cVoTb={}
    local cTb=xxlCellMag:ins():getCellTb()
    for k,v in pairs(cTb) do
        cVoTb[k]={type=v.vo.type, id=v.vo.id, zType=v.vo.zType, isXc=v.vo.isXc, isHc=v.vo.isHc, lpType=v.vo.lpType, isPass=v.vo.isPass}
    end
    tb.cellTb=G_Json.encode(cVoTb)

    local cjson=G_Json.encode(tb)
    G_setCache("xxl_chapter_data",cjson)

    print("save_xxl_data", cjson)
end

function xxlFightSceneVoApi:showResultDialog(layerNum, parent, data)
    local td=xxlFightSceneResultDialog:new()
    td:init(layerNum, parent, data)
end

function xxlFightSceneVoApi:checkAllDie()
	-- 检查所有怪物是否死光
	local isAllDie_m=true
	local mtb=xxlMonsterMag:ins():getMTb()
	for k,v in pairs(mtb) do
		if v.vo.hp>0 then
			isAllDie_m=false
		end
	end
	-- 检查所有玩家是否死光
	local isAllDie_s=true
	local stb=xxlSoliderMag:ins():getSTb()
	for k,v in pairs(stb) do
		if v.vo.hp>0 then
			isAllDie_s=false
		end
	end

	if isAllDie_s==true then
		xxlCellMag:ins().touchState="over"
	elseif isAllDie_m==true then
		xxlCellMag:ins().touchState="over"
	end
	return isAllDie_m
end

-- 开始消除，进行战斗逻辑的排布
function xxlFightSceneVoApi:startXc(xcTb)
	local function attFun()
		local pNum=0
		local function beAttFun(cell, monster)
			local function checkHp()
				print("pNum......", pNum, #xcTb)
        		pNum=pNum+1
        		if pNum==#xcTb then
        			self:checkAllDie()
	        		self:checkIsOver()
	        	end
			end

			local cellType=cell.vo.lpType
			print(cell.vo.type, cellType, "cellType.....")
			-- 找不到攻击对象
			if monster==nil or monster.vo.hp<=0 then
				xxlSoliderVoApi:addLp(cellType, true)
				checkHp()
			else
				xxlSoliderVoApi:addLp(cellType)
				monster:beAttEff(cell.vo, checkHp)
			end
		end

		local function beAttFun2(cell, monster)
			local cellType=cell.vo.lpType
			-- 找不到攻击对象
			if monster==nil or monster.vo.hp<=0 then
				xxlSoliderVoApi:addLp(cellType, true)
			else
				xxlSoliderVoApi:addLp(cellType)
				monster:beAttEff(cell.vo)
			end
		end

		local function beAttFun3(cell,monster,isEnd)
			local allXcTb=xxlCellVoApi:getXcCellTb()
			if #allXcTb>2 then
				beAttFun2(cell, monster)

				if isEnd==true then
					xxlCellVoApi:xcCellTb(allXcTb)
				end
			else
				beAttFun(cell, monster)
			end
		end

		-- 向上填补特效
	    local function upFun()
	    	xxlCellVoApi:cellUp(xcTb)
	    	-- xxlCellMag:ins():testLog()
	    end
	    XE_dealyFun(xxlCellEff:ins().effLayer, 0.1, upFun)

	    -- 攻击特效
		for k,v in pairs(xcTb) do
			v.vo.lpType=v.vo:getType2()
			xxlCellEff:ins():playHitEff(v, beAttFun3, k==#xcTb)
		end
	end
	
	-- 所有格子消除特效
	for k2,v2 in pairs(xcTb) do
		xxlCellEff:ins():hide(v2, k2==#xcTb and attFun)
    end
end

-- 复活
function xxlFightSceneVoApi:fhSolider()
	-- 复活士兵
	local sTb=xxlSoliderMag:ins():getSTb()
    for k,v in pairs(sTb) do
        v:fuHuo()
    end
    xxlSoliderMag:ins():setSTb(sTb)
    xxlCellMag:ins().touchState="waitBegan"
end



