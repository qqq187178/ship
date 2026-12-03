TDMapSceneVoApi = {
	mapSceneSp=nil,
    mapSp=nil,
	mapDataCfg=nil,
	mapHNum=0,
	mapLNum=0,
    curChapterId=1,
    curChapterCfg=nil,
    startCellTb={}, --起点格子
    buildCellTb={},
    pathCellTb={}, --路径

	mspTb={}, --当前地图怪物列表
	tdspTb={}, --当前地图塔列表
	bulletTb={}, --所有子弹列表
	buildPanel=nil,
	buildResNum=0, --建造需要的资源
	mapHp=0,
	speed=1,
	tickFun=nil,
	isOther=nil,
	idx=nil,
}

function TDMapSceneVoApi:getTdCfg()
	if self.isOther~=nil then
        return towerDefenceStationCfg
    else
    	return towerDefenceCfg
    end
end

function TDMapSceneVoApi:getIsOther()
	return self.isOther
end

function TDMapSceneVoApi:getIdx()
	return self.idx
end

function TDMapSceneVoApi:initMapData(mapDataCfg, chapterId, isOther, idx)
	self.mapDataCfg=mapDataCfg
	self.curChapterId=chapterId
	self.isOther=nil
	self.isOther=isOther
	self.idx=idx
	-- 解析地图数据
end

-- 显示结果面板 胜利or失败
function TDMapSceneVoApi:showResult(isWin, layerNum)
    local starNum=self:getStarNum()
  	local function realSwitchSubTab(fn, data)
        local ret, sData = base:checkServerData(data)
        if ret == true and sData.data.towerDefence then
        	TDSelectChapterVoApi:update(sData.data.towerDefence)
    		
  			local td=TDFightResultDialog:new()
    		td:init(4, sceneGame, {isWin=isWin})

    		if isWin==true then
    			G_sendGerEvent("e1004")
    		end

    		if starNum>0 and chapterTaskVoApi and chapterTaskVoApi.addTaskProgressByType then
    			chapterTaskVoApi:addTaskProgressByType("jq19", self.curChapterId)
    		end
        end
    end
    
    if self:getIsOther()~=nil then
    	local td=TDFightResultDialog:new()
    	td:init(4, sceneGame, {isWin=isWin}, self.isOther)
    else
    	socketHelper:towerDefence_end(self.curChapterId%10000, self.curChapterId>10000 and 2 or 1, starNum, nil, realSwitchSubTab)
    end
end

function TDMapSceneVoApi:getStarNum()
    local mapHp=self:getMapHp()
    local starHpTb=self:getCurChapterCfg().remainHp
    local starNum=0
    for k,v in pairs(starHpTb) do
        if mapHp>=v then
            starNum=k
        end
    end
    return starNum, starHpTb[3]
end

-- 显示造塔面板
function TDMapSceneVoApi:addBuildPanel(cell)
	local mapLayer=TDMapVoApi:getMapTowerNode()
	local vo=cell.vo
    local towerIdTb=nil
    if self:getIsOther()~=nil then
        towerIdTb=self:getTdCfg().towerTypeNum
    else
        towerIdTb=TDSelectChapterVoApi:getUseTowerb()
    end
    local pos=ccp(vo.sx-G_getPx(mapLayer), vo.sy-G_getPy(mapLayer))
    local curResNum=self:getResNum()
    local scale=math.max(1, 1/self.mapSp.sceneScale)
    if scale>1 then
    	scale=1+(scale-1)*0.5
    end
    local scale2=scale>1 and 1+(scale-1)*0.5 or 1
    local posTb={ccp(pos.x, pos.y+100*scale2), ccp(pos.x-150*scale2, pos.y), ccp(pos.x+150*scale2, pos.y), ccp(pos.x, pos.y-120*scale2), }

	if TDGuideMgr.isGuiding == true then
		if TDGuideMgr:getCurStep()==TDGuideMgr.stepNum_chapterStart+1 then
	        TDGuideMgr:toNextStep()
	    end
	else
		local mapSp=self:getMapSp()
	    local max
	    local ax,ay=0,0
	    for k,v in pairs(posTb) do
	    	local p=mapSp.sceneSp:convertToWorldSpace(posTb[k])
	    	if p.x<35 then
	    		ax=math.min(ax, p.x)-35
    		elseif p.x>G_SW-35 then
    			ax=math.max(ax, p.x-G_SW)+35
    		end
    		if p.y<35 then
	    		ay=math.min(ay, p.y)-35
    		elseif p.y>G_SH-65 then
    			ay=math.max(ay, p.y-G_SH)+65
    		end
	    end
	    -- local ap=mapSp.sceneSp:convertToNodeSpace(ccp(ax, ay))
	    local ascale=1--1/mapSp.sceneScale
	    local x1=ax*ascale
	    local y1=ay*ascale
	    local cx=G_getPx(mapSp.clayer)
	    local cy=G_getPy(mapSp.clayer)

	    mapSp:showFocus(cx-x1, cy-y1)
    end
	local function touchFun()
		if self.buildPanel then
			self.buildPanel:removeFromParentAndCleanup(true)
			self.buildPanel=nil
		end
		self.tickFun=nil
    end
    self.buildPanel=G_addScale9Sp(mapLayer, ccp(0, 0), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(self.mapDataCfg.mapW, self.mapDataCfg.mapH), {anchorCcp=ccp(0,0), opacity=0, callFun=touchFun, layerNum=5, childNum=99999, touchNum=3} )

    local function buildFun(tdId)
    	if TDGuideMgr.isGuiding == true then
			if TDGuideMgr:getCurStep()==TDGuideMgr.stepNum_chapterBuild-1 then
		        TDGuideMgr:toNextStep()
		    end
		end
    	TDSoundMag:playSound(5)
	    local tdCfg=self:getTdCfg().casemateList[tdId]
	    local posTb=ccp(vo.sx, vo.sy)
	    local tdsp=TDTowerVoApi:getTower(tdCfg, posTb, cell)
	    cell:setTower(tdsp)
	    self:addTdsp(tdsp)
	    touchFun()
	    self.tickFun=nil
    end

    local lbTb={}
    for k,v in pairs(towerIdTb) do
    	if v and v>0 and self.curChapterCfg.cMaxLv[k] then
    		local tcfg=self:getTdCfg().casemateList[v]
	    	local needNum1=tcfg.lvUpNeedRes[1]
		    local enabled1=curResNum>=needNum1

		    local buildBtn=G_addBtn(self.buildPanel, 5, posTb[k], k, "td_tower_btnbkg2.png", "td_tower_btnbkg2.png", buildFun, {anchorCcp=ccp(0.5,0.5), childNum=6, tag=v, enabled=enabled1, lbTag=105, fsize=18, scale=scale})
		    local iconSp=G_addSp(buildBtn, ccp(35,40), "td_icon_"..tcfg.type..".png", {anchorCcp=ccp(0.5,0.5)})

		    local buildLb=tolua.cast(buildBtn:getChildByTag(105),"CCLabelTTF")
	    	buildLb:setString(needNum1)
	    	buildLb:setPosition(G_getPx(buildLb), G_getPy(buildLb)-15)
	    	if needNum1>curResNum then
	    		buildLb:setColor(G_ColorRed)
	    	end
	    	table.insert(lbTb, buildBtn)
		end
    end
    local function callFun()
    	for k,v in pairs(towerIdTb) do
	    	if v and v>0 and self.curChapterCfg.cMaxLv[k] then
		    	local needNum1=self:getTdCfg().casemateList[v].lvUpNeedRes[1]
		    	local curResNum=self:getResNum()
			    local enabled1=curResNum>=needNum1
			    local buildBtn=lbTb[k]
			    local buildLb=tolua.cast(buildBtn:getChildByTag(105),"CCLabelTTF")
			    buildBtn:setEnabled(enabled1)
			    if enabled1==false then
		    		buildLb:setColor(G_ColorRed)
		    	else
		    		buildLb:setColor(G_ColorWhite)
		    	end
			end
	    end
    end
    self.tickFun=callFun
end

function TDMapSceneVoApi:getTickFun()
	return self.tickFun
end

-- 显示升级拆除面板
function TDMapSceneVoApi:addLevelUpPanel(cell)
	local mapLayer=TDMapVoApi:getMapTowerNode()
    local tvo=cell.tower.vo
    local addY=60
    if tvo.type==3 then
    	addY=105
	elseif tvo.type==4 then
		addY=120
	end
    local pos=ccp(cell.vo.sx-G_getPx(mapLayer), cell.vo.sy-G_getPy(mapLayer)+addY)

	local function touchFun()
		if cell and cell.tower then
			cell.tower.fwSp:setVisible(false)
		end
		self.mapSceneSp:hideTowerInfo()
		if self.buildPanel then
			self.buildPanel:removeFromParentAndCleanup(true)
			self.buildPanel=nil
		end
		self.tickFun=nil
    end
    self.buildPanel=G_addScale9Sp(mapLayer, ccp(0, 0), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(self.mapDataCfg.mapW, self.mapDataCfg.mapH), {anchorCcp=ccp(0,0), opacity=0, callFun=touchFun, layerNum=5, childNum=99999, touchNum=3} )

    cell.tower.fwSp:setVisible(true)
    self.mapSceneSp:showTowerInfo(tvo)

    local function levelUpFun()
    	TDSoundMag:playSound(6)
		cell.tower.fwSp:setVisible(false)
		self:setResNum(self:getResNum()-tvo.lvUpNeedRes)
    	cell.tower:levelUp()
    	touchFun()
    	self.tickFun=nil
    end
    local function removeFun()
    	if TDGuideMgr:canClose(self.curChapterId)==false then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("td_lb18"),30)
            do return end
        end
    	self:setResNum(self:getResNum()+tvo.composeGetRes)
    	cell:removeBuild()
    	touchFun()
    	self.tickFun=nil
    end
    local lvLb=nil
    local lvBtn=nil
    local addLbY=15
    local maxLv=self.curChapterCfg.cMaxLv[tvo.type] or 1

    local scale=1/self.mapSp.sceneScale
    if scale>1 then
    	scale=1+(scale-1)*0.5
    end
    local scale2=scale>1 and 1+(scale-1)*0.5 or 1

    -- G_addSp(self.buildPanel, pos, "td_tower_btn_bkg.png", {anchorCcp=ccp(0.5,0), scale=scale})
    if tvo.lv<maxLv then
    	local btnEnabled=self:getResNum()>=tvo.lvUpNeedRes
    	lvBtn=G_addBtn(self.buildPanel, 5, ccp(pos.x, pos.y+100*scale2), "", "td_tower_btn_levelup.png", "td_tower_btn_levelup.png", levelUpFun, {anchorCcp=ccp(0.5,0.5), childNum=6, enabled=btnEnabled, lbTag=101, scale=scale})
    	lvLb=tolua.cast(lvBtn:getChildByTag(101),"CCLabelTTF")
    	lvLb:setString(tvo.lvUpNeedRes)
    	lvLb:setPosition(G_getPx(lvLb), G_getPy(lvLb)-addLbY)
    	if btnEnabled==false then
    		lvLb:setColor(G_ColorRed)
    	end

    	local removeBtn=G_addBtn(self.buildPanel, 5, ccp(pos.x, pos.y-130*scale2), "", "td_tower_btn_sell.png", "td_tower_btn_sell.png", removeFun, {anchorCcp=ccp(0.5,0.5), childNum=6, lbTag=102, fsize=18, scale=scale})
    	local remLb=tolua.cast(removeBtn:getChildByTag(102),"CCLabelTTF")
    	remLb:setString(tvo.composeGetRes)
    	remLb:setPosition(G_getPx(remLb), G_getPy(remLb)-addLbY)
    else
    	local removeBtn=G_addBtn(self.buildPanel, 5, ccp(pos.x, pos.y-130*scale2), "", "td_tower_btn_sell.png", "td_tower_btn_sell.png", removeFun, {anchorCcp=ccp(0.5,0.5), childNum=6, lbTag=103, fsize=18, scale=scale})
    	local remLb=tolua.cast(removeBtn:getChildByTag(103),"CCLabelTTF")
    	remLb:setString(tvo.composeGetRes)
    	remLb:setPosition(G_getPx(remLb), G_getPy(remLb)-addLbY)
    end
    
    local function callFun()
    	if lvLb then
	    	local btnEnabled=self:getResNum()>=tvo.lvUpNeedRes
	    	if btnEnabled==false then
	    		lvLb:setColor(G_ColorRed)
	    		lvBtn:setEnabled(false)
	    	else
	    		lvLb:setColor(G_ColorWhite)
	    		lvBtn:setEnabled(true)
	    	end
	    end
    end
    self.tickFun=callFun
end

function TDMapSceneVoApi:initMap(mapLayer, layerNum, mapDataCfg, mapSceneSp)
	self.mapDataCfg=mapDataCfg
	self.mapHNum=math.ceil(mapDataCfg.mapW/mapDataCfg.mapGridW)
	self.mapLNum=math.ceil(mapDataCfg.mapH/mapDataCfg.mapGridH)
	self.mapSp=TDMap:new(mapLayer, layerNum, mapDataCfg)
	self.pathCellTb=TDMapVoApi:getPathTb()
	self.curChapterCfg=TDSelectChapterVoApi:getChaptInfoById(self.curChapterId).cfg
	self:setResNum(self.curChapterCfg.initNums)
	self.mapSceneSp=mapSceneSp
	self:setMapHp((self.curChapterCfg.maxHp))
end

-- type=1 重来
function TDMapSceneVoApi:quitGame(chapterId)
	if self.mapSceneSp then
		self.mapSceneSp:close()
		G_closeAllCommonDialog()
		print("jfdslfjsdlf......")
		if playerVoApi:getTutorial()<10 and TDGuideMgr.isFirst==true then
			 TDGuideMgr.isFirst=false
             TDGuideMgr:startNewGuid()
        else
        	TDSelectChapterDialog:showDialog(3, chapterId)
        end
    end
end

function TDMapSceneVoApi:setMapHp(mapHp)
	mapHp=math.max(0, mapHp)
	if self.mapSceneSp then
		self.mapSceneSp:updateMapHp(mapHp)
	end
	self.mapHp=mapHp
	if mapHp==0 then
		self:gameOver(false)
	end
end

function TDMapSceneVoApi:getMapHp()
	return self.mapHp
end

function TDMapSceneVoApi:gameOver(isWin, layerNum)
	self.mapSceneSp.going=false
	TDSoundMag:stopAllSound()
	self:showResult(isWin, layerNum)
	if isWin==true then
        PlayEffect(audioCfg.battle_win)
    else
        PlayEffect(audioCfg.battle_lose)
    end
end


-- 子弹
function TDMapSceneVoApi:addBullet(bsp)
	table.insert(self.bulletTb, bsp)
end

function TDMapSceneVoApi:getBulletTb()
	return self.bulletTb
end

function TDMapSceneVoApi:deleteBullet(idx)
	table.remove(self.bulletTb, idx, 1)
end


function TDMapSceneVoApi:addMsp(msp)
	table.insert(self.mspTb, msp)
end

function TDMapSceneVoApi:getMspTb()
	return self.mspTb
end

function TDMapSceneVoApi:setMspTb(mspTb)
	self.mspTb=mspTb
end

-- function TDMapSceneVoApi:deleteMsp(id)
-- 	for k,v in pairs(self.mspTb) do
-- 		if v.vo and v.vo.id==id then
-- 			-- table.remove(self.mspTb, k, 1)
-- 			self.mspTb[k]:dispose()

-- 			return
-- 		end
-- 	end
-- end

function TDMapSceneVoApi:setSpeed(speed)
	if self.mapSceneSp and self.speed~=speed then
		self.mapSceneSp:setSpeed(speed)
		self.speed=speed

		-- 重置下所有怪的移动速度
		local mtb=TDMapSceneVoApi:getMspTb()
	    for k,v in pairs(mtb) do
	        if v and v.vo and v.vo.resetSpeed then
	            v.vo:resetSpeed()
	        end
	    end

	 --    -- 重置下所有塔的攻击速度
		-- local tdTb=TDMapSceneVoApi:getTdspTb()
	 --    for k,v in pairs(tdTb) do
	 --        if v and v.vo and v.vo.resetSpeed then
	 --            v.vo:resetSpeed()
	 --        end
	 --    end
	end
end

function TDMapSceneVoApi:getSpeed()
	return self.speed
end

function TDMapSceneVoApi:getResNum()
	return self.buildResNum
end

function TDMapSceneVoApi:setResNum(resNum)
	if self.mapSceneSp then
		self.mapSceneSp:updateResNum(resNum)
	end
	self.buildResNum=resNum
end


function TDMapSceneVoApi:addTdsp(tdsp)
	local needNum=tdsp.vo.cfg.lvUpNeedRes[tdsp.vo.lv]
	self:setResNum(self:getResNum()-needNum)
	table.insert(self.tdspTb, tdsp)
end

function TDMapSceneVoApi:getTdspTb()
	return self.tdspTb
end

function TDMapSceneVoApi:deleteTdsp(tid)
	for k,v in pairs(self.tdspTb) do
		if v.vo.tid==tid then
			v:dispose()
			table.remove(self.tdspTb, k, 1)
			return
		end
	end
end

function TDMapSceneVoApi:getCurChapterCfg()
	return self.curChapterCfg
end

function TDMapSceneVoApi:getNextChapterCfg()
	local nextCfg=TDSelectChapterVoApi:getChaptInfoById(self.curChapterId+1)
    local nextIsLock=nextCfg and TDSelectChapterVoApi:isLock(self.curChapterId+1)

    print("xxxxldsjfdls.....", nextIsLock, nextCfg)
	if nextIsLock==false then
		nextCfg=nextCfg.cfg
	else
		nextCfg=self.curChapterCfg
	end

	return nextCfg
end

function TDMapSceneVoApi:setStartCell(cellSp)
	table.insert(self.startCellTb, cellSp)
end

function TDMapSceneVoApi:getStartCellTb()
	return self.startCellTb
end

function TDMapSceneVoApi:setBuildCell(cellSp)
	table.insert(self.buildCellTb, cellSp)
end

function TDMapSceneVoApi:getBuildCellTb()
	return self.buildCellTb
end

function TDMapSceneVoApi:getMapSp()
	return self.mapSp
end

function TDMapSceneVoApi:getCurMapData()
	return self.mapDataCfg
end

function TDMapSceneVoApi:getMapHNum()
	return self.mapHNum
end

function TDMapSceneVoApi:getMapLNum()
	return self.mapHNum
end

function TDMapSceneVoApi:getMapSceneSp()
	return self.mapSceneSp
end

function TDMapSceneVoApi:dispose()
	self.isOther=nil
	self.idx=nil
	self.mapSceneSp=nil
	self.mapSp=nil
	self.mapDataCfg=nil
	self.mapHNum=0
	self.mapLNum=0
    self.curChapterNum=1
    self.curChapterCfg=nil
    self.speed=1

    self.buildPanel=nil

    self.startCellTb={} --起点格子
    self.buildCellTb={}
    self.pathCellTb={} --路径

    for k,v in pairs(self.mspTb) do
    	v:dispose()
    end

    for k,v in pairs(self.tdspTb) do
    	v:dispose()
    end

	self.mspTb={} --当前地图怪物列表
	self.tdspTb={} --当前地图塔列表
	self.bulletTb={}

    local allCell=TDMapVoApi:getMapCell()
    for k,v in pairs(allCell) do
    	v:dispose()
    end

	TDMap:dispose()
	TDMapVoApi:dispose()

	TDBirthplaceCtr:dispose()
end
