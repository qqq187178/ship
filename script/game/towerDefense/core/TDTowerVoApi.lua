TDTowerVoApi = {
	
}

function TDTowerVoApi:getTower(cfg, posTb, cell)
	local tdSp=TDTower:new()
	local tdVo=TDTowerVo:new()
	tdVo:init(cfg, posTb, cell)
	tdSp:init(tdVo)
	return tdSp
end

function TDTowerVoApi:getMapMonsterIdTb(chapterId)
	local cfg=nil
	if TDMapSceneVoApi:getIsOther()~=nil then
		cfg=TDMapSceneVoApi:getTdCfg().levelList[TDMapSceneVoApi:getIdx()].startRid
	else
		local diff=chapterId>10000 and 2 or 1
		cfg=TDMapSceneVoApi:getTdCfg().levelList[diff][chapterId%10000].startRid
	end
	local idTb={}

	for k,v in pairs(cfg) do
		for m,n in pairs(v) do
			local cfg2=TDMapSceneVoApi:getTdCfg().roundList[n]
			if cfg2 then
				for w,h in pairs(cfg2.monsters) do
					local imgId=TDMapSceneVoApi:getTdCfg().monsterList[h].image
					if idTb[imgId]==nil then
						idTb[imgId]=1
					end
				end
			end
		end
	end
	return idTb
end

function TDTowerVoApi:getSp(tvo)
	local tParentSp=TDMapVoApi:getMapTowerNode()
	local imageId=tvo.imageId
	local addY=50
	local addX=0
	if tvo.type==3 then
		addX=2
		addY=80
	elseif tvo.type==4 then
		addX=5
		addY=80
		if tvo.cid==14 then
			addX=0
			addY=90
		elseif tvo.cid==15 then
			addY=100
		elseif tvo.cid==16 then
			addX=0
			addY=100
		end
	end
	local function clkFun()
		tvo.cell:buildFun()
	end
	local tNode=G_addSp(tParentSp, ccp(tvo.sx+addX, tvo.sy+addY), "t"..imageId.."_dz.png", {anchorCcp=ccp(0.5,0.5), chilNum=10, layerNum=tvo.cell.layerNum, touchNum=2, callFun=clkFun})
	local cx=G_getW(tNode)*0.5
	G_addSp(tNode, ccp(cx, 10), "td_lv_bkg.png", {anchorCcp=ccp(0.5,0.5)})
	local lb=G_addLb(tNode, ccp(cx, 10), "1", 22, {anchorCcp=ccp(0.5,0.5)})
	lb:setTag(66)

	if tvo.type==1 then
		self:getSp1(tvo, tNode)
	elseif tvo.type==2 then
		self:getSp2(tvo, tNode)
	elseif tvo.type==3 then
		self:getSp3(tvo, tNode)
	elseif tvo.type==4 then
		self:getSp4(tvo, tNode)
	end

	return tNode
end

function TDTowerVoApi:getSp1(tvo, tNode)
	local rid=self:getRidByR(tvo.r)
	tvo.rid=rid
	local cx=G_getW(tNode)*0.5
	local cy=G_getH(tNode)*0.5
	G_addSp(tNode, ccp(cx, cy), "t"..tvo.imageId.."_a1_"..rid..".png", {tag=6688, anchorCcp=ccp(0.5,0.5)})
end

function TDTowerVoApi:getSp2(tvo, tNode)
	local rid=self:getRidByR(tvo.r)
	tvo.rid=rid
	local cx=G_getW(tNode)*0.5
	local cy=G_getH(tNode)*0.5
	G_addSp(tNode, ccp(cx, cy), "t"..tvo.imageId.."_a2_"..rid..".png", {tag=6689, anchorCcp=ccp(0.5,0.5)})

	G_addSp(tNode, ccp(cx, cy), "t"..tvo.imageId.."_a1_"..rid..".png", {tag=6688, anchorCcp=ccp(0.5,0.5)})

end

function TDTowerVoApi:getSp3(tvo, tNode)
	local rid=self:getRidByR(tvo.r)
    local curSpeed=TDMapSceneVoApi:getSpeed()
	tvo.rid=rid
	local cx=G_getW(tNode)*0.5
	local cy=G_getH(tNode)*0.5
	
    if tvo.cid==9 then
	    self.t3EffSp2=G_addOneEff(tNode, ccp(cx-2, cy+56.5), 8, "td_fire_t3_a1_", {delay=0.05/curSpeed, anchorCcp=ccp(0.5, 0.5), scale=0.43})
	    self.t3EffSp3=G_addOneEff(tNode, ccp(cx-2, cy+56.5), 8, "td_fire_t3_a1_", {delay=0.05/curSpeed, anchorCcp=ccp(0.5, 0.5), scale=0.43, isReverse=true})
	    self.t3EffSp4=G_addOneEff(tNode, ccp(cx-2, cy+51.5), 8, "td_fire_t3_a1_", {delay=0.05/curSpeed, anchorCcp=ccp(0.5, 0.5), scale=0.65})

	    G_addOneEff(tNode, ccp(cx, cy), 8, "t"..tvo.imageId.."_a1_",{delay=0.1,isblend=false})
	    self.t3EffSp1=G_addOneEff(tNode, ccp(cx, cy+99.5), 8, "td_fire_t3_a2_", {delay=0.05/curSpeed, anchorCcp=ccp(0.5, 0.5)})
    elseif tvo.cid==10 then
    	self.t3EffSp2=G_addOneEff(tNode, ccp(cx-2, cy+70), 8, "td_fire_t3_a1_", {delay=0.05/curSpeed, anchorCcp=ccp(0.5, 0.5), scale=0.95})
    	G_addOneEff(tNode, ccp(cx, cy), 8, "t"..tvo.imageId.."_a1_",{delay=0.1,isblend=false})
        self.t3EffSp1=G_addOneEff(tNode, ccp(cx, cy+113), 8, "td_fire_t3_a2_", {delay=0.05/curSpeed, anchorCcp=ccp(0.5, 0.5)})
    elseif tvo.cid==11 then
    	self.t3EffSp2=G_addOneEff(tNode, ccp(cx-2, cy+73.5), 8, "td_fire_t3_a1_", {delay=0.05/curSpeed, anchorCcp=ccp(0.5, 0.5), scale=1.03})
        G_addOneEff(tNode, ccp(cx, cy), 8, "t"..tvo.imageId.."_a1_",{delay=0.1,isblend=false})
        self.t3EffSp1=G_addOneEff(tNode, ccp(cx-4, cy+119.5), 8, "td_fire_t3_a2_", {delay=0.05/curSpeed, anchorCcp=ccp(0.5, 0.5)})
    elseif tvo.cid==12 then    	
    	self.t3EffSp2=G_addOneEff(tNode, ccp(cx-2, cy+67), 8, "td_fire_t3_a1_", {delay=0.05/curSpeed, anchorCcp=ccp(0.5, 0.5), scale=0.95})
    	self.t3EffSp3=G_addOneEff(tNode, ccp(cx-2, cy+52), 8, "td_fire_t3_a1_", {delay=0.05/curSpeed, anchorCcp=ccp(0.5, 0.5), scale=0.6})
	    G_addOneEff(tNode, ccp(cx, cy), 8, "t"..tvo.imageId.."_a1_",{delay=0.1,isblend=false})
	    self.t3EffSp1=G_addOneEff(tNode, ccp(cx-2, cy+101), 8, "td_fire_t3_a1_", {delay=0.05/curSpeed, anchorCcp=ccp(0.5, 0.5), scale=0.6})
    end


end

function TDTowerVoApi:getSp4(tvo, tNode)
	local rid=self:getRidByR(tvo.r)
	tvo.rid=rid
	local curSpeed=TDMapSceneVoApi:getSpeed()
	local cx=G_getW(tNode)*0.5
	local cy=G_getH(tNode)*0.5
	G_addOneEff(tNode, ccp(cx, cy), 8, "t"..tvo.imageId.."_a1_", {delay=0.1,isblend=false})

	if tvo.cid==13 then
		G_addOneEff(tNode, ccp(cx-5, cy+69), 8, "td_fire_t4_a1_", {delay=0.05/curSpeed, anchorCcp=ccp(0.5, 0.5)})
	elseif tvo.cid==14 then
		G_addOneEff(tNode, ccp(cx, cy+79), 8, "td_fire_t4_a1_", {delay=0.05/curSpeed, anchorCcp=ccp(0.5, 0.5)})
	elseif tvo.cid==15 then
		G_addOneEff(tNode, ccp(cx-3.5, cy+88.5), 8, "td_fire_t4_a1_", {delay=0.05/curSpeed, anchorCcp=ccp(0.5, 0.5)})
	elseif tvo.cid==16 then
		G_addOneEff(tNode, ccp(cx, cy+93.5), 8, "td_fire_t4_a1_", {delay=0.05/curSpeed, anchorCcp=ccp(0.5, 0.5)})
	end
end

function TDTowerVoApi:rotationSp(tvo, tNode, r)
	local rid=self:getRidByR(r)
	if tvo.type==1 then
		self:rotationSp1(tvo, tNode, rid)
	elseif tvo.type==2 then
		self:rotationSp2(tvo, tNode, rid)
	-- elseif tvo.type==3 then
	-- 	self:rotationSp3(tvo, tNode, rid)
	-- elseif tvo.type==4 then
	-- 	self:rotationSp4(tvo, tNode, rid)
	end
end

function TDTowerVoApi:rotationSp1(tvo, tNode, rid)
	local tsp=tolua.cast(tNode:getChildByTag(6688),"LuaCCSprite")
	if rid~=tvo.rid then
		tvo.rid=rid
		tsp:initWithSpriteFrameName("t"..tvo.imageId.."_a1_"..rid..".png")
	end
end

function TDTowerVoApi:rotationSp2(tvo, tNode, rid, r)
	local tsp=tolua.cast(tNode:getChildByTag(6688),"LuaCCSprite")
	if rid~=tvo.rid then
		tvo.rid=rid
		tsp:initWithSpriteFrameName("t"..tvo.imageId.."_a1_"..rid..".png")

		local tsp=tolua.cast(tNode:getChildByTag(6689),"LuaCCSprite")
		tsp:initWithSpriteFrameName("t"..tvo.imageId.."_a2_"..rid..".png")
	end
end

-- function TDTowerVoApi:rotationSp3(tvo, tNode, rid, r)
-- 	self:rotationSp1(tvo, tNode, rid, r)
-- end

-- function TDTowerVoApi:rotationSp4(tvo, tNode, rid, r)
-- 	self:rotationSp1(tvo, tNode, rid, r)
-- end

function TDTowerVoApi:getRidByR(r)
	return TDMonsterVoApi:getRid(r)
end

-- 被炮塔攻击，头上掉下个炸弹，爆炸
function TDTowerVoApi:attEff1(tvo, sx, sy)
	local curSpeed=TDMapSceneVoApi:getSpeed()
	local mr=tvo.eValue*0.5 --四分之一的直径
	local tParentSp=TDMapVoApi:getMapTowerNode()
	local scale=tvo.eValue/400*2
	G_addOneEff(tParentSp, ccp(sx-mr, sy+mr), 10, "td_fire_t1_a2_", {delay=0.05/curSpeed, isOne=true,isblend=false, scale=scale})
	
	local function callFun1( ... )
        G_addOneEff(tParentSp, ccp(sx+mr, sy+mr), 10, "td_fire_t1_a2_", {delay=0.05/curSpeed, isOne=true,isblend=false, scale=scale})
    end
    E_dealyFun(tParentSp, 0.1, callFun1)

    local function callFun2( ... )
        G_addOneEff(tParentSp, ccp(sx, sy-mr), 10, "td_fire_t1_a2_", {delay=0.05/curSpeed, isOne=true,isblend=false, scale=scale})
    end
    E_dealyFun(tParentSp, 0.2, callFun2)

    local eValue=tvo.eValue
    local eValue2=tvo.eValue2
    local attNum=tvo.dmg

    local parentSp=TDMapVoApi:getMapMainNode()
    local effSp=G_addSp(parentSp, ccp(sx, sy), "td_ty.png", {anchorCcp=ccp(0.5,0.5), opacity=200})
    effSp:setScale(eValue*2/G_getW(effSp))

    local function callFun( ... )
		TDSoundMag:playSound(7)
        effSp:removeFromParentAndCleanup(true)
        effSp=nil

        -- 查找范围内的某几个目标进行伤害
        local dis=eValue
        local findNum=eValue2
        local mTb=TDTowerVoApi:monsterRound(sx, sy, dis, findNum)
        for k,v in pairs(mTb) do
            v:beAtt(attNum)
        end
    end
    E_dealyFun(effSp, 0.05*12/curSpeed, callFun)
end

-- 以某一点为中心，查找指定距离内的N个怪
function TDTowerVoApi:monsterRound(sx, sy, dis, findNum)
	local findNum=(findNum==nil or findNum==-1) and 9999 or findNum
	local fTb={}
	local mTb=TDMapSceneVoApi:getMspTb()
    -- 检查所有怪物判断是否进行攻打
    for k,v in pairs(mTb) do
    	if v and v.vo then
	    	local isIns=G_inOval(sx, sy, v.vo.sx, v.vo.sy, dis, dis)
	        if isIns==true then
	            table.insert(fTb, v)
	        end
	    end
    end
    return fTb
end