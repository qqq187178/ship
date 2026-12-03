-- 战机革新第一个页签
planeZjgxTab1={}

function planeZjgxTab1:new()
    local nc={}
    setmetatable(nc, self)
    self.__index=self

    return nc
end 

function planeZjgxTab1:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent
	self.bottomBgHeight=185
	
    self:initTableView()

	self:initBottomLayer()

	local function refreshSkillTree(event,data)
        self:refreshSkillTreeLayer()
    end
    self.refreshListener=refreshSkillTree
    eventDispatcher:addEventListener("plane.newskill.refresh",self.refreshListener)


    return self.bgLayer
end

--刷新技能树
function planeZjgxTab1:refreshSkillTreeLayer()
    -- local selectedTabIndex = self.selectedTabIndex
	-- for k,v in pairs(self.tvTable) do
	-- 	self.selectedTabIndex=k
	-- 	local recordPoint=v:getRecordPoint()
    --     v:reloadData()
    --     v:recoverToRecordPoint(recordPoint)
	-- end

	if self.tv then
		local recordPoint=self.tv:getRecordPoint()
        self.tv:reloadData()
        self.tv:recoverToRecordPoint(recordPoint)
	end

	-- self.selectedTabIndex = selectedTabIndex
	if self.asTb then
		for sid,v in pairs(self.asTb) do
			local function useSkill() --使用技能
				self:useActiveSkill(sid)
			end
			local skillSp=tolua.cast(v[1],"CCSprite")
			local skillPos=ccp(skillSp:getPosition())
			if skillSp then
				skillSp:removeFromParentAndCleanup(true)
				skillSp,self.asTb[sid][1]=nil,nil
	        	self.asUseStateTb[sid]=nil
			end
			local sinfo,maxLv=planeZjgxVoApi:getNewSkillInfoById(sid)
			local slv=sinfo.lv or 0
			local lvLb=tolua.cast(v[2],"CCLabelTTF")
			if lvLb then
				lvLb:setString(getlocal("fightLevel",{slv}))
			end
			if slv>0 then
				lvLb:setVisible(true)
				skillSp=planeZjgxVoApi:getNewSkillIcon(sid,useSkill)
				skillSp:setTouchPriority(-(self.layerNum-1)*20-5)
			else
				lvLb:setVisible(false)
				skillSp=planeZjgxVoApi:getNewSkillIcon(sid,nil,true)
				local lockSp=CCSprite:createWithSpriteFrameName("LockIconCheckPoint.png")
				lockSp:setPosition(getCenterPoint(skillSp))
				skillSp:addChild(lockSp)
				local function goToSkill()
					self:jumpToSkill(sid)
				end
				local touchBg=LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10,10,1,1),goToSkill)
				touchBg:setContentSize(skillSp:getContentSize())
				touchBg:setTouchPriority(-(self.layerNum-1)*20-5)
				touchBg:setPosition(getCenterPoint(skillSp))
				touchBg:setOpacity(0)
				skillSp:addChild(touchBg)
			end
			skillSp:setScale(0.8)
			-- skillSp:setPosition(skillPos)
			-- self.bgLayer:addChild(skillSp,3)
			self.asTb[sid][1]=skillSp
			-- self:refreshActiveSkillUseState(sid)

		end
	end
	if self.btnTv then
		-- local recordPoint=self.btnTv:getRecordPoint()
        -- self.btnTv:reloadData()
        -- self.btnTv:recoverToRecordPoint(recordPoint)

		self.btnTv:reloadData()
	end
	self:refreshStudyPoint()
end

function planeZjgxTab1:initTableView()
	-- 底图
	local treeBg = G_addSp_noPlist(self.bgLayer, "public/plane/planeZjgx/plane_zjgx_treeBg.jpg", ccp(G_SW*0.5,G_SH - 85), {anchorCcp=ccp(0.5,1), childNum=1})	
	treeBg:setScaleY((G_SH - 85 - self.bottomBgHeight)/G_getH(treeBg))
    self.nscfg=planeZjgxVoApi:getNewSkillCfg()
	self.studyPoint=planeZjgxVoApi:getStudyPoint()

    self.nsBgWidth,self.nsBgHeight=128,154
	self.spaceX,self.spaceY=30,50
	local tabHeight = 0
	self.tvWidth,self.tvHeight=G_SW-20,G_SH-100-185-tabHeight
	self.cellHeight=8*self.nsBgHeight+7*self.spaceY
	local tvY = G_SH-100-tabHeight-self.tvHeight

	local function callBack(...)
	   return self:eventHandler(...)
	end

	local hd=LuaEventHandler:createHandler(callBack)
	local tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.tvWidth,self.tvHeight),nil)
	tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
	tv:setPosition((G_SW-self.tvWidth)/2,tvY)
	tv:setMaxDisToBottomOrTop(80)
    self.tv = tv
    self.bgLayer:addChild(tv, 2)

end

function planeZjgxTab1:eventHandler(handler,fn,idx,cel)
	if fn=="numberOfCellsInTableView" then
		return 1
	elseif fn=="tableCellSizeForIndex" then
		return  CCSizeMake(self.tvWidth,self.cellHeight)
	elseif fn=="tableCellAtIndex" then
		local cell=CCTableViewCell:new()
		cell:autorelease()

		local leftPosX,centerPosX=(self.tvWidth-3*self.spaceX-4*self.nsBgWidth)/2,self.tvWidth/2
		local nsPosY=self.cellHeight
		local fontSize=20
		local cfg = self.nscfg.tree

		

		for k,v in pairs(cfg) do
			local firstPosX=centerPosX
			if (k%2)>0 then
				firstPosX=leftPosX+self.nsBgWidth/2
			end
			for sidx,sid in pairs(v) do
				local shadowBg=LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10,10,1,1),function()end)
				shadowBg:setContentSize(CCSizeMake(self.nsBgWidth,self.nsBgHeight))
				shadowBg:setPosition(firstPosX+(sidx-1)*(self.nsBgWidth+self.spaceX),nsPosY-self.nsBgHeight/2)
				shadowBg:setOpacity(0)
				cell:addChild(shadowBg)
				local nsBg
				local function touchSkill()
				    if G_checkClickEnable()==false then
			            do
			                return
			            end
			        else
			            base.setWaitTime=G_getCurDeviceMillTime()
			        end
        			if self and self.tv and self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
        				local function realHandler()
							if self:isGermanyHandle(sid) then -- s20技能特殊处理
            					smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("achievement_willOpen"),28)
								do return end
							end
							if self.selectSp then --点击去掉选中效果
								self.selectSp:removeFromParentAndCleanup(true)
								self.selectSp,self.jumpSid=nil,nil
							end

							planeZjgxVoApi:showStudySD(self.layerNum+1, sid, getlocal("plane_skill_study"), self)
						end
						G_touchedItem(nsBg,realHandler,0.8)
        			end
				end
				local bgName = "plane_zjgx_skillIconBg.png"
				nsBg=LuaCCSprite:createWithSpriteFrameName(bgName,touchSkill)
				nsBg:setPosition(getCenterPoint(shadowBg))
				nsBg:setTouchPriority(((-(self.layerNum-1)*20-2)))
				shadowBg:addChild(nsBg,3)

				if self.jumpSid and self.jumpSid==sid then --如果该技能被选中，显示选中效果
					local selectSp=LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(4,4,1,1),function ()end)
					selectSp:setContentSize(CCSizeMake(self.nsBgWidth-4,self.nsBgHeight-4))
					selectSp:setPosition(getCenterPoint(shadowBg))
					selectSp:setOpacity(0)
					shadowBg:addChild(selectSp)
					self.selectSp=selectSp

					--选中技能做缩放效果
					local scaleTo1=CCScaleTo:create(0.1,0.8)
					local scaleTo2=CCScaleTo:create(0.1,1)
					local acArr=CCArray:create()
					acArr:addObject(scaleTo1)
					acArr:addObject(scaleTo2)
					local seq=CCSequence:create(acArr)
					shadowBg:runAction(seq)
				end

				local sinfo,maxLv=planeZjgxVoApi:getNewSkillInfoById(sid)
				local lv=sinfo.lv or 0

				local scale=0.8
				local skillBgPic
				local stype=self.nscfg.skill[sid].type --技能类型
				if stype==0 then --被动技能
					skillBgPic="plane_zjgx_skillIconFrame"
				else --主动技能
					skillBgPic="plane_zjgx_skillIconFrame1"
				end

				if lv > 0 and lv >= maxLv then
					skillBgPic=skillBgPic.."_max"
				end
				skillBgPic=skillBgPic..".png"

				local skillBg=CCSprite:createWithSpriteFrameName(skillBgPic)
				skillBg:setScale(scale)
				skillBg:setPosition(G_getW(nsBg)/2, 72)
				nsBg:addChild(skillBg)

				local skillSp
				if self:isGermanyHandle(sid) then --德国平台戏谑技能特殊处理（不能使用） todo
					skillSp=CCSprite:createWithSpriteFrameName("BlackAlphaBg.png")
					skillSp:setOpacity(0)
				else
					local unlockFlag=planeZjgxVoApi:isNewSkillUnlock(sid)
					if unlockFlag==false then --未解锁
						skillSp=planeZjgxVoApi:getNewSkillIcon(sid,nil,true)
					else
						skillSp=planeZjgxVoApi:getNewSkillIcon(sid)
					end
				end
				skillSp:setPosition(getCenterPoint(skillBg))
				skillBg:addChild(skillSp)

				if planeZjgxVoApi:isNewSkillStudying(sid) then --正在研究中
					G_addOneEff(skillSp, getCenterPoint(skillSp), 15, "plane_zjgx_studyingEff_", {scale = 1, childNum=1, blendInfo={GL_SRC_ALPHA,GL_ONE}})

					-- if stype == 0 then
					-- 	G_addOneEff(skillSp, getCenterPoint(skillSp), 15, "plane_zjgx_studyingEff_", {scale = 1, childNum=1, blendInfo={GL_SRC_ALPHA,GL_ONE}})
					-- else
					-- 	G_addFlicker(skillSp,2.5,2.5,getCenterPoint(skillSp))
					-- end
				end
				local nameStr
				if G_getCurChoseLanguage()~="cn" and G_getCurChoseLanguage()~="tw" then
					-- 因为文字爆框严重，去掉技能树上面所有关于技能的说明，仅保留点击之后的技能说明文字
					nameStr = ""
				else
					if self:isGermanyHandle(sid) == true then
						nameStr = ""
					else
						nameStr = planeZjgxVoApi:getNewSkillNameStr(sid)
					end
				end

				-- 技能名字
				local nameLb=GetTTFLabelWrap(nameStr, G_getLS(18, 16),CCSizeMake(self.nsBgWidth,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
				nameLb:setAnchorPoint(ccp(0.5,0.5))
				nameLb:setPosition(G_getW(nsBg)/2, G_getH(nsBg) - 18)
				nsBg:addChild(nameLb)
				if self:isGermanyHandle(sid)~=true then --德国特殊处理
					local scalex,scaley=1,1
			        local scheduleStr=lv.."/"..maxLv

					local lvLb = G_addLb(nsBg, ccp(nsBg:getContentSize().width/2, 15), scheduleStr, 20, {anchorCcp=ccp(0.5,0.5)})
					if lv >= maxLv then
						lvLb:setString(getlocal("tech_level_max"))
					else
						-- 升级条件是否满足
						local canUpGrade = planeZjgxVoApi:checkUpgradeRequire(sid)
						if canUpGrade then
							lvLb:setColor(G_ColorEquipGreen)
						else
							lvLb:setColor(G_ColorRed)
						end
					end
				end
			end

			--画技能树的线
	        if (k%2)==0 then --主动技能所在行
				local upLineSp=CCSprite:createWithSpriteFrameName("plane_zjgx_line1.png")
        		upLineSp:setPosition(self.tvWidth/2,nsPosY+self.spaceY/2)
        		cell:addChild(upLineSp,2)
        		if k~=SizeOfTable(cfg) then
					local downLineSp=CCSprite:createWithSpriteFrameName("plane_zjgx_line1.png")
	        		downLineSp:setPosition(self.tvWidth/2,nsPosY-self.nsBgHeight-self.spaceY/2)
					downLineSp:setFlipY(true)
	        		cell:addChild(downLineSp,2)
        		end
	        else --被动技能所在行
				for i=1,3 do
	        		local lineSp=CCSprite:createWithSpriteFrameName("plane_zjgx_line3.png")
	        		lineSp:setPosition(leftPosX+i*self.nsBgWidth+(2*i-1)/2*self.spaceX,nsPosY-self.nsBgHeight/2)
	        		cell:addChild(lineSp,2)
	        	end
	        end

			nsPosY=nsPosY-self.nsBgHeight-self.spaceY
		end

		return cell
	elseif fn=="ccTouchBegan" then
	   self.isMoved=false
	   return true
   elseif fn=="ccTouchMoved" then
		self.isMoved=true
   elseif fn=="ccTouchEnded"  then
	   
   end
end

function planeZjgxTab1:initBottomLayer()

	local function nilFunc()
	end
	local bottomBg = G_addScale9Sp(self.bgLayer, ccp(G_SW/2, 0), "plane_zjgx_botBg.png", CCRect(110, 91, 1, 1), CCSizeMake(G_SW, self.bottomBgHeight), {childNum=1, touchNum=5, layerNum=self.layerNum, callFun=nilFunc, anchorCcp=ccp(0.5, 0)})

   	--研究值状态
	local point,maxPoint=planeZjgxVoApi:getStudyPoint()
	local pw,ph=342,14
	if point<0 then
		point=0
	end
    local per=(point/maxPoint)*100

	local function touchBar()
		local returnSpeed = planeZjgxVoApi:getStudyPointReturnSpeed()
    	smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("plane_studypoint_tip",{GetTimeStr(returnSpeed, true)}),28)
	end
    local pointBarBg=LuaCCScale9Sprite:createWithSpriteFrameName("plane_zjgx_proBg.png",CCRect(4,4,1,1),touchBar)
	pointBarBg:setTouchPriority(-(self.layerNum-1)*20-5)
    pointBarBg:setContentSize(CCSizeMake(pw,ph))
    pointBarBg:setPosition(G_SW/2,self.bottomBgHeight-25)
    self.bgLayer:addChild(pointBarBg, 3)
    local pointBar=CCSprite:createWithSpriteFrameName("plane_zjgx_pro.png")
    local studyTimerSp=CCProgressTimer:create(pointBar)
    studyTimerSp:setMidpoint(ccp(0,1))
    studyTimerSp:setBarChangeRate(ccp(1,0))
    studyTimerSp:setType(kCCProgressTimerTypeBar)
    studyTimerSp:setPosition(pointBarBg:getPosition())
    self.bgLayer:addChild(studyTimerSp, 4)
    studyTimerSp:setPercentage(per)
    self.studyTimerSp=studyTimerSp

    local scheduleStr=point.."/"..maxPoint
    local studyTimerLb=GetTTFLabel(scheduleStr,18)
    studyTimerLb:setPosition(pointBarBg:getPosition())
    self.bgLayer:addChild(studyTimerLb, 5)
    self.studyTimerLb=studyTimerLb
 
    local propKey=planeZjgxVoApi:getStudyPointProp()
    self.studyPid=tonumber(RemoveFirstChar(propKey))
    local num=bagVoApi:getItemNumId(self.studyPid)

	local propCfg = {p={}}
	propCfg.p[propKey] = 1
	local itemData = FormatItem(propCfg)[1]

	-- 道具图标及数量
	local studyPropSp = G_getItemIcon(itemData, 50, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, 1)
	studyPropSp:setPosition(ccp(120, pointBarBg:getPositionY()))
	self.bgLayer:addChild(studyPropSp, 4)

	-- local numBg = G_addScale9Sp(self.bgLayer, ccp(studyPropSp:getPositionX(),studyPropSp:getPositionY()-37), "BlackAlphaBg.png", CCRect(10, 10, 1, 1), CCSizeMake(60, ), {childNum=4, anchorCcp=ccp(0.5,0.5)})
	local studyPropNumLb = G_addLb(self.bgLayer, ccp(studyPropSp:getPositionX(),studyPropSp:getPositionY()-30), tostring(num), 18, {anchorCcp=ccp(0.5,0.5), childNum=4})
	self.studyPropNumLb=studyPropNumLb
	-- 加号

	local function buyCallBack ( ... )
		--刷新道具及研究值
		self:refreshStudyPoint()
	end

	local function exchange()
    	local function realHandler()
    		planeZjgxVoApi:buyStudyProp(buyCallBack,self.layerNum+1, propKey)
    	end
		realHandler()
    end
	local addPropBtn = G_addSp(self.bgLayer, ccp(G_SW-120, pointBarBg:getPositionY()), "newUI_plusBtn.png", {anchorCcp=ccp(0.5, 0.5), childNum=4, touchNum=5, layerNum=self.layerNum, callFun=exchange})
    if num>0 or (point>=maxPoint) then
		addPropBtn:setPositionX(99999)
	else
		addPropBtn:setPositionX(G_SW-120)
    end
    self.addPropBtn=addPropBtn

    --主动技能
    self.asUseStateTb={} --主动技能生效和冷却cd显示
    self.asUseCdTb={}--主动技能冷却cd显示
    self.asTb={} --主动技能
    self.cellNum=SizeOfTable(self.nscfg.activeSkill)

    local gapX = 60
    local gapY = 0
    self.btnCellWidth = 140
    self.btnCellHeight = 135

    local function callBack(...)
        return self:eventHandlerBtn(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.btnTv=LuaCCTableView:createHorizontalWithEventHandler(hd,CCSizeMake(G_VisibleSizeWidth-gapX*2,self.btnCellHeight),nil)
    self.btnTv:setTableViewTouchPriority(-(self.layerNum-1)*20-6)
    self.btnTv:setPosition(ccp(gapX,gapY))
    self.bgLayer:addChild(self.btnTv,5)

    --遮罩
    local shadowBgLeft = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png", CCRect(10, 10, 1, 1), function()end)
    shadowBgLeft:setContentSize(CCSizeMake(gapX, self.btnCellHeight))
    shadowBgLeft:setAnchorPoint(ccp(0, 0))
    shadowBgLeft:setPosition(ccp(0, gapY))
    shadowBgLeft:setTouchPriority(-(self.layerNum-1)*20-7)
    shadowBgLeft:setOpacity(0)
    self.bgLayer:addChild(shadowBgLeft, 10)

    local shadowBgRight = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png", CCRect(10, 10, 1, 1), function()end)
    shadowBgRight:setContentSize(CCSizeMake(gapX, self.btnCellHeight))
    shadowBgRight:setAnchorPoint(ccp(1, 0))
    shadowBgRight:setPosition(ccp(G_VisibleSizeWidth, gapY))
    shadowBgRight:setTouchPriority(-(self.layerNum-1)*20-7)
    shadowBgRight:setOpacity(0)
    self.bgLayer:addChild(shadowBgRight, 10)
end

function planeZjgxTab1:arrowPlay( parent )
-- 	local scale1 = CCScaleTo:create(0.5, 0.8)
--     local scale2 = CCScaleTo:create(0.5, 1)
--     local acArr = CCArray:create()
--     acArr:addObject(scale1)
--     acArr:addObject(scale2)
--     local seq=CCSequence:create(acArr)
--     local repeatForever=CCRepeatForever:create(seq)
--     parent:runAction(repeatForever)
end

--跳转到指定技能的问题
function planeZjgxTab1:jumpToSkill(sid)
	if self.tv==nil then
		do return end
	end
	self.jumpSid=sid
	local jumpIdx=1
	local cfg = self.nscfg.tree
	for layerIdx,layerCfg in pairs(cfg) do
		for k,v in pairs(layerCfg) do
			if tostring(sid)==tostring(v) then --找出要跳转的技能id
				jumpIdx=layerIdx
				do break end
			end
		end
	end
	local minJumpH,maxJumpH=-(self.cellHeight-self.tvHeight),0
	local jumpHeight=jumpIdx*self.nsBgHeight+(jumpIdx-1)*self.spaceY-self.tvHeight+self.nsBgHeight/2
	local recordPoint=self.tv:getRecordPoint()
    recordPoint.y=0-(self.cellHeight-self.tvHeight-jumpHeight)
    if recordPoint.y>maxJumpH then
    	recordPoint.y=maxJumpH
	elseif recordPoint.y<minJumpH then
		recordPoint.y=minJumpH
    end
    self.tv:reloadData()
    self.tv:recoverToRecordPoint(recordPoint)
end

--这里是tableView的详细逻辑 handler:方法索引  fn:方法名 idx:cell索引 cel:cell
function planeZjgxTab1:eventHandlerBtn(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        return self.cellNum
    elseif fn=="tableCellSizeForIndex" then
        local tmpSize
        tmpSize=CCSizeMake(self.btnCellWidth,self.btnCellHeight)
        return  tmpSize
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local point,maxPoint=planeZjgxVoApi:getStudyPoint()
        local pw,ph=638,24
        if point<0 then
            point=0
        end
        local per=(point/maxPoint)*100

        local offsetX,iconWidth=30,113
        local skillSpPosY = self.btnCellHeight/2 + 26
        local leftPosX=(G_VisibleSizeWidth-3*offsetX-4*iconWidth)/2
        local fontSize,scale,skillBgHeight=20,0.8,90
        -- for k,sid in pairs(self.nscfg.activeSkill) do
        local sid = self.nscfg.activeSkill[idx+1]
            local posX=iconWidth/2
            if self:isGermanyHandle(sid) then --德国平台戏谑技能特殊处理（不能使用）
                -- local skillSp=CCSprite:createWithSpriteFrameName("BlackAlphaBg.png")
                -- skillSp:setScale(scale)
                -- skillSp:setPosition(posX,skillSpPosY)
				-- skillSp:setOpacity(0)
                -- cell:addChild(skillSp,3)
				-- local function touchFunc()
				-- 	smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("achievement_willOpen"),28)
				-- end
				-- local skillBg = G_addSp(cell, ccp(skillSp:getPositionX(), skillSp:getPositionY()), "plane_zjgx_skillIconFrame1.png", {childNum=2, touchNum=5, layerNum=self.layerNum, callFun=touchFunc, anchorCcp=ccp(0.5, 0.5)})
				-- skillBg:setScale(skillBgHeight/skillBg:getContentSize().height)
            else
                local function useSkill() --使用技能
                    self:useActiveSkill(sid)
                end
                local sinfo,maxLv=planeZjgxVoApi:getNewSkillInfoById(sid)
                local slv=(sinfo.lv or 0)
                local skillSp
                if slv>0 then
                    skillSp=planeZjgxVoApi:getNewSkillIcon(sid,useSkill)
                    skillSp:setTouchPriority(-(self.layerNum-1)*20-5)
                else
                    skillSp=planeZjgxVoApi:getNewSkillIcon(sid,nil,true)
                    local lockSp=CCSprite:createWithSpriteFrameName("LockIconCheckPoint.png")
                    lockSp:setPosition(getCenterPoint(skillSp))
                    skillSp:addChild(lockSp)
                    local function goToSkill()
                        self:jumpToSkill(sid)
                    end
                    local touchBg=LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10,10,1,1),goToSkill)
                    touchBg:setContentSize(skillSp:getContentSize())
                    touchBg:setTouchPriority(-(self.layerNum-1)*20-5)
                    touchBg:setPosition(getCenterPoint(skillSp))
                    touchBg:setOpacity(0)
                    skillSp:addChild(touchBg)
                end
                skillSp:setScale(scale)
                skillSp:setPosition(posX,skillSpPosY)
                cell:addChild(skillSp,3)

				local skillBgStr = "plane_zjgx_skillIconFrame1.png"
				if slv > 0 and slv >= maxLv then
					skillBgStr = "plane_zjgx_skillIconFrame1_max.png"
				end

                local skillBg=CCSprite:createWithSpriteFrameName(skillBgStr)
                skillBg:setPosition(skillSp:getPosition())
                skillBg:setScale(skillBgHeight/skillBg:getContentSize().height)
                cell:addChild(skillBg,2)

                local lvLb=GetTTFLabel(getlocal("fightLevel",{slv}),fontSize-2)
                lvLb:setAnchorPoint(ccp(0.5, 0))
                lvLb:setPosition(skillSp:getPositionX(),skillSp:getPositionY()-skillBgHeight/2 + 5)
                cell:addChild(lvLb,3)
                if slv==0 then
                    lvLb:setVisible(false)
                end
                local lvinfo=planeZjgxVoApi:getNewSkillCfgByLv(sid,sinfo.lv)
                local cost=0
                if lvinfo and lvinfo.cost then
                    cost=lvinfo.cost
                end
                local costLb=GetTTFLabel(tostring(cost),fontSize-2)
                costLb:setAnchorPoint(ccp(1,0.5))
                cell:addChild(costLb,3)

				-- 研究值道具
				local propKey=planeZjgxVoApi:getStudyPointProp()
				local propCfg = {p={}}
				propCfg.p[propKey] = 1
				local itemData = FormatItem(propCfg)[1]
			
				-- 道具图标及花费数量
				local iconSize = 30
				local studySp = G_getItemIcon(itemData, iconSize, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, 1)
				studySp:setAnchorPoint(ccp(0.5, 0.5))
                cell:addChild(studySp,3)
                local costWidth=costLb:getContentSize().width+25
                costLb:setPosition(skillSp:getPositionX()+15,skillSp:getPositionY()-skillBgHeight/2-15)
                studySp:setPosition(costLb:getPositionX()+iconSize/2,costLb:getPositionY())
                if point<cost then
                    costLb:setColor(G_ColorRed)
                else
                    costLb:setColor(G_ColorWhite)
                end
                if cost==0 then
                    costLb:setVisible(false)
                    studySp:setVisible(false)
                end
                self.asTb[sid]={skillSp,lvLb,costLb,studySp}

                self:refreshActiveSkillUseState(sid)
            end
        -- end


        return cell
    elseif fn=="ccTouchBegan" then
        self.isMoved=false
        return true
    elseif fn=="ccTouchMoved" then
        self.isMoved=true
    elseif fn=="ccTouchEnded"  then

    end
end

function planeZjgxTab1:useActiveSkill(sid)
	local function realUse()
		local useFlag,et=planeZjgxVoApi:getNewActiveSkillUseFlag(sid)
        local sinfo,maxLv=planeZjgxVoApi:getNewSkillInfoById(sid)
        local activeFlag = true
        if useFlag~=0 and sinfo and sinfo.l and sinfo.t then
            local scfg=planeZjgxVoApi:getNewSkillCfgByLv(sid,sinfo.l)
            if scfg then
                timeStr = (sinfo.t+scfg.cd-base.serverTime)
                if timeStr<0 then
                    activeFlag = false
                end
            end
        elseif useFlag==0 then
            activeFlag = false
        end
		if activeFlag then --正在冷却不能使用
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("backstage29105"),28)
			do return end
		end
		if sinfo.lv==nil or tonumber(sinfo.lv)==0 then --等级为0，不能使用
			do return end
		end
		local studyPoint=planeZjgxVoApi:getStudyPoint()
		local lvinfo=planeZjgxVoApi:getNewSkillCfgByLv(sid,sinfo.lv)
		if lvinfo and lvinfo.cost and lvinfo.cost>studyPoint then --研究值不够
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("backstage29106"),28)
			do return end
		end
		--使用技能的逻辑处理
		local function refresh(gives)
			self:refreshActiveSkillUseState(sid)
			self:refreshStudyPoint()
			if sid=="s5" and gives then --使用赠送部队的技能时弹出赠送部队的面板 todo
				local rewardTb={o={}}
				local rewardIndex = 1
				for k, v in pairs(gives) do
					local tempTb = {}
					tempTb[k] = v
					rewardTb.o[rewardIndex] = tempTb

					rewardIndex = rewardIndex + 1
				end
				local reward=FormatItem(rewardTb)
				G_showRewardTip(reward,true,nil)
			end
			-- if sid=="s35" and gives then --使用空投时赠送的礼物
			-- 	planeVoApi:showPlaneSkillTreeActiveSmallDialog(sid,self.layerNum+1,nil,gives) --随机的礼物面板
			-- end
			-- if sid=="s40" then --使用振奋时随机的技能
			-- 	planeVoApi:showPlaneSkillTreeActiveSmallDialog(sid,self.layerNum+1,nil) --随机的技能面板
			-- end
			if sid~="s5" then --显示技能已生效提示
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("plane_skill_takeEffect"),28)
			end
		end

		if sid=="s20" and G_checkSwitchOpen("zjgx_s20Switch") == false then
			smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("plane_skill_sillPropmpt1"),28)
			do return end
		end

		local function useSkill()
			planeZjgxVoApi:useNewActiveSkill(sid,refresh)
		end
		
		local function onConfirm()
			if sid=="s20" and G_checkSwitchOpen("zjgx_s20Switch") == true then
				useSkill()
			elseif sid ~= "s20" then
				useSkill()
			end
		end
        smallDialog:showSureAndCancle("PanelHeaderPopup.png", CCSizeMake(550, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), onConfirm, getlocal("dialog_title_prompt"), getlocal("activeSkillUse_secondTip",{planeZjgxVoApi:getNewSkillNameStr(sid),lvinfo.cost}), nil, self.layerNum + 1)
	end
	local skillSp=tolua.cast(self.asTb[sid][1],"CCSprite")
	if skillSp then
		G_touchedItem(skillSp,realUse,0.8*skillSp:getScale())
	end
end

--刷新指定主动技能的状态
function planeZjgxTab1:refreshActiveSkillUseState(sid)
	local useFlag,et,cdTime=planeZjgxVoApi:getNewActiveSkillUseFlag(sid)
	local sinfo,maxLv=planeZjgxVoApi:getNewSkillInfoById(sid)
	local scfg=planeZjgxVoApi:getNewSkillCfgByLv(sid,sinfo.l)
    local lvinfo=planeZjgxVoApi:getNewSkillCfgByLv(sid,sinfo.lv)
	if self.asTb[sid]==nil then
		do return end
	end
	-- print("sid,useFlag===???",sid,useFlag)
	if useFlag~=0 then --技能正在使用中
		local skillSp=tolua.cast(self.asTb[sid][1],"CCSprite")
		if skillSp==nil then
			do return end
		end

		--cd进度条
	    local useCdTimerSp
		if self.asUseCdTb[sid]==nil then
			-- local psCdSprite=CCSprite:createWithSpriteFrameName("worldBoom_barGreen.png")
			-- psCdSprite:setOpacity(255*0.7)
			-- useCdTimerSp=CCProgressTimer:create(psCdSprite)
		    -- useCdTimerSp:setType(kCCProgressTimerTypeRadial) --圆形进度条
		    -- useCdTimerSp:setReverseProgress(true) --顺时针进度条
		    -- useCdTimerSp:setPosition(getCenterPoint(skillSp))
		    -- skillSp:addChild(useCdTimerSp)
	        self.asUseCdTb[sid]={useCdTimerSp}
	    else
	    	useCdTimerSp=tolua.cast(self.asUseCdTb[sid][1],"CCProgressTimer")
		end
		local cdEndTime = sinfo.t+scfg.cd
		local leftCdTime=cdEndTime-base.serverTime
		if leftCdTime<0 then
			leftCdTime=0
		end
		local cdPer
		if scfg.cd == 0 then
			cdPer = 1
		else
			cdPer=(leftCdTime/scfg.cd)*100
		end
		-- print("sid,per,leftCdTime,cdTime",sid,cdPer,leftCdTime,scfg.cd)
		if useCdTimerSp then
	        useCdTimerSp:setPercentage(cdPer)
		end

		--生效中
		local fontSize=18
		local useTimerSp,useTimerLb,useStateLb,stateBg
		if self.asUseStateTb[sid]==nil then
	        useTimerLb=GetTTFLabel("",fontSize)
	        useTimerLb:setColor(G_ColorRed)
	        useTimerLb:setScale(1/skillSp:getScale())
		   	skillSp:addChild(useTimerLb,3)
	        useStateLb=GetTTFLabel("",fontSize)
	        useStateLb:setColor(G_ColorGreenNew)
	        useStateLb:setScale(1/skillSp:getScale())
	        skillSp:addChild(useStateLb,3)
            stateBg=CCSprite:createWithSpriteFrameName("plane_zjgx_skillIconFrame1_mask.png")
            stateBg:setOpacity(255*0.7)
			stateBg:setScale(0.8)
		    skillSp:addChild(stateBg,2)
	        self.asUseStateTb[sid]={useTimerSp,useTimerLb,useStateLb,stateBg}
	    else
	    	useTimerSp,useTimerLb,useStateLb,stateBg=tolua.cast(self.asUseStateTb[sid][1],"CCProgressTimer"),tolua.cast(self.asUseStateTb[sid][2],"CCLabelTTF"),tolua.cast(self.asUseStateTb[sid][3],"CCLabelTTF"),tolua.cast(self.asUseStateTb[sid][4],"CCSprite")
		end
		local bgWidth,bgHeight=80,0
		local leftTime=et-base.serverTime
		if leftTime<0 then
			leftTime=0
		end
		local per=(leftTime/cdTime)*100
		-- print("sid,per,leftTime,cdTime",sid,per,leftTime,cdTime)
		if useTimerSp then
	        useTimerSp:setPercentage(per)
		end
        local stateStr
		if useFlag==1 then --生效中
			stateStr=getlocal("into_effect")
		end
		useTimerLb:setString(GetTimeStr(leftTime))
		bgHeight=useTimerLb:getContentSize().height
		if stateStr then
			useStateLb:setString(stateStr)
			useStateLb:setPosition(skillSp:getContentSize().width/2,skillSp:getContentSize().height/2+useStateLb:getContentSize().height/2)
			useTimerLb:setPosition(skillSp:getContentSize().width/2,skillSp:getContentSize().height/2-useTimerLb:getContentSize().height/2)
			bgHeight=bgHeight+useStateLb:getContentSize().height
		else
			if useTimerSp then
		        useTimerSp:removeFromParentAndCleanup(true)
				useTimerSp=nil
			end
			useStateLb:setVisible(false)
			useTimerLb:setPosition(getCenterPoint(skillSp))
		end
	    stateBg:setPosition(getCenterPoint(skillSp))
	else --技能未使用状态
		if self.asUseStateTb[sid] then
			local useTimerSp,useTimerLb,useStateLb,stateBg=self.asUseStateTb[sid][1],self.asUseStateTb[sid][2],self.asUseStateTb[sid][3],self.asUseStateTb[sid][4]
			if useTimerSp and tolua.cast(useTimerSp,"CCProgressTimer") then
				useTimerSp:removeFromParentAndCleanup(true)
				useTimerSp=nil
			end
			if useTimerLb and tolua.cast(useTimerLb,"CCLabelTTF") then
				useTimerLb:removeFromParentAndCleanup(true)
				useTimerLb=nil
			end
			if useStateLb and tolua.cast(useStateLb,"CCLabelTTF") then
				useStateLb:removeFromParentAndCleanup(true)
				useStateLb=nil
			end
			if stateBg and tolua.cast(stateBg,"CCSprite") then
				stateBg:removeFromParentAndCleanup(true)
				stateBg=nil
			end
			self.asUseStateTb[sid]=nil
		end
		if self.asUseCdTb[sid] then
			local useCdTimerSp = self.asUseCdTb[sid][1]
			if useCdTimerSp and tolua.cast(useCdTimerSp,"CCProgressTimer") then
				useCdTimerSp:removeFromParentAndCleanup(true)
				useCdTimerSp=nil
			end
		end
	end
end

--刷新研究值相关（包括道具数量和研究值）
function planeZjgxTab1:refreshStudyPoint()
	local point,maxPoint,refreshTs=planeZjgxVoApi:getStudyPoint()
	if self.studyTimerSp and self.studyTimerLb then
		local per=(point/maxPoint)*100
	    local scheduleStr=point.."/"..maxPoint
	    self.studyTimerSp:setPercentage(per)
	    self.studyTimerLb:setString(scheduleStr)
	end
	if self.studyPropNumLb and self.addPropBtn then
		local ownNum=bagVoApi:getItemNumId(self.studyPid)
		if ownNum>0  or (point>=maxPoint) then
			self.addPropBtn:setPositionX(99999)
		else
			self.addPropBtn:setPositionX(G_SW-120)
		end
		self.studyPropNumLb:setString(tostring(ownNum))
	end
	for sid,v in pairs(self.asTb) do
		local skillSp,costLb,studySp=v[1],v[3],v[4]
		if skillSp and tolua.cast(skillSp,"CCSprite") and costLb and tolua.cast(costLb,"CCLabelTTF") and studySp and tolua.cast(studySp,"CCSprite") then
			local sinfo=planeZjgxVoApi:getNewSkillInfoById(sid)
			local lvinfo=planeZjgxVoApi:getNewSkillCfgByLv(sid,sinfo.lv)
			local cost=0
			if lvinfo and lvinfo.cost then
				cost=lvinfo.cost
			end
			costLb:setString(tostring(cost))
			if point<cost then
				costLb:setColor(G_ColorRed)
			else
				costLb:setColor(G_ColorWhite)
			end
			if cost==0 then
				costLb:setVisible(false)
				studySp:setVisible(false)
			else
				costLb:setVisible(true)
				studySp:setVisible(true)
			end
			costLb:setPositionX(skillSp:getPositionX()+15)
			studySp:setPositionX(costLb:getPositionX()+15)
		end
	end
end

function planeZjgxTab1:isGermanyHandle(sid)
	if sid and sid=="s20" then
		return false
	end
end

function planeZjgxTab1:tick()
	for k,sid in pairs(self.nscfg.activeSkill) do
		self:refreshActiveSkillUseState(sid)
	end
	local curPoint=planeZjgxVoApi:getStudyPoint()
	if self.studyPoint~=curPoint then
		self:refreshStudyPoint()
	end
end

function planeZjgxTab1:dispose()
    self.layerNum = nil
	G_rj("public/plane/planeZjgx/plane_zjgx_treeBg.jpg")

	if self.refreshListener then
		eventDispatcher:removeEventListener("plane.newskill.refresh",self.refreshListener)
	end
	self.studyPoint = nil
    self.nsBgWidth = nil
    self.nsBgHeight = nil
	self.spaceX = nil
    self.spaceY = nil
	self.tvWidth = nil
    self.tvHeight = nil
	self.cellHeight = nil
	self.nscfg = nil
	self.tv = nil
	self.studyPropNumLb = nil
	self.addPropBtn = nil

    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
    self = nil
end