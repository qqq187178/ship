begingPurifyingDialog2 = commonDialog:new()

function begingPurifyingDialog2:new(parent,report,vo,count,typeFlag,typeTb,position,tankId,oldLevel,doType,jldsLeftNum)
	local nc = {}
	setmetatable(nc, self)
	self.__index = self
	self.parent = parent
	self.report1=report
	self.itemVo=vo-- doType == 2 时代表大师数据  否则就是配件数据
	self.count = count
	self.typeFlag = typeFlag
	self.typeTb=typeTb
	self.position=position
	self.tankId=tankId
	self.oldLevel=oldLevel
	self.isEnd=false
	self.doType = doType or 1

	self.jldsLeftNum = jldsLeftNum --精炼大师活动力才用这个

	CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/acMingjiangjiantou.plist")
	
	return nc
end	

function begingPurifyingDialog2:resetTab()
    self.panelLineBg:setContentSize(CCSizeMake(G_VisibleSizeWidth-20, G_VisibleSizeHeight - 100))
    self.panelLineBg:setPosition(ccp(G_VisibleSizeWidth/2, self.bgLayer:getContentSize().height/2-36))  
end	

function begingPurifyingDialog2:initLayer()

	self.cellHeightTb = {}
	local function bsClick()
	end
	local backSprie =LuaCCScale9Sprite:createWithSpriteFrameName("newUI_bkg6.png",CCRect(9, 9, 2, 2),bsClick)
	backSprie:setContentSize(CCSizeMake(self.bgLayer:getContentSize().width-40, 230))
	backSprie:ignoreAnchorPointForPosition(false);
	backSprie:setAnchorPoint(ccp(0.5,1));
	backSprie:setIsSallow(false)
	backSprie:setPosition(ccp(self.bgLayer:getContentSize().width/2,self.bgLayer:getContentSize().height-100))
	backSprie:setTouchPriority(-(self.layerNum-1)*20-1)
	self.bgLayer:addChild(backSprie,1)

	AddProgramTimer(backSprie,ccp(backSprie:getContentSize().width/2,160),110,nil,nil,"VipIconYellowBarBg.png","VipIconYellowBar.png",111,barWScale,nil)
	self.loadingBar = tolua.cast(backSprie:getChildByTag(110),"CCProgressTimer")
	self.loadingBarBg = tolua.cast(backSprie:getChildByTag(111),"CCSprite")
	self.loadingBarBg:setRotation(180)
	self.loadingBar:setRotation(180)
	self.loadingBar:setScaleX(1.15)
	self.loadingBarBg:setScaleX(1.15)
	self.loadingBar:setScaleY(1.3)
	self.loadingBarBg:setScaleY(1.3)
	self.loadingBar:setMidpoint(ccp(1,0))
	self.loadingBar:setPercentage(0)

	self.percentTb={0,self.count/5,self.count/5*2,self.count/5*3,self.count/5*4,self.count}
	local w = 60
	local addw = self.loadingBar:getContentSize().width*1.15/5-2
	for k,v in pairs(self.percentTb) do
		local lb = GetTTFLabel(tostring(v),25)
		backSprie:addChild(lb)
		lb:setPosition(ccp(w+(k-1)*addw,55))

		local jiantouLinag = CCSprite:createWithSpriteFrameName("acMingjiangjiantouliang.png")
		jiantouLinag:setPosition(ccp(w+(k-1)*addw,105))
		jiantouLinag:setRotation(180)
		jiantouLinag:setScale(1.2)
		backSprie:addChild(jiantouLinag)

		local jiantouAn = CCSprite:createWithSpriteFrameName("acMingjiangjiantouan.png")
		jiantouAn:setPosition(ccp(w+(k-1)*addw,105))
		jiantouAn:setRotation(180)
		jiantouAn:setScale(1.2)
		backSprie:addChild(jiantouAn)

		if k==1 then
			self.jiantouLinag1=jiantouLinag
			self.jiantouAn1=jiantouAn
		end
		if k==2 then
			self.jiantouLinag2=jiantouLinag
			self.jiantouAn2=jiantouAn
		end
		if k==3 then
			self.jiantouLinag3=jiantouLinag
			self.jiantouAn3=jiantouAn
		end
		if k==4 then
			self.jiantouLinag4=jiantouLinag
			self.jiantouAn4=jiantouAn
		end
		if k==5 then
			self.jiantouLinag5=jiantouLinag
			self.jiantouAn5=jiantouAn
		end
		if k==6 then
			self.jiantouLinag6=jiantouLinag
			self.jiantouAn6=jiantouAn
		end
	end


	local function btnPurifyingCallback()
		if base.harmonyversion == 1 and self.doType == 1 then
            local usedTimes = accessoryVoApi:getSuccinct_nums(self.typeFlag)
            local maxTimes = accessoryVoApi:getPurifyTimesByFlag(self.typeFlag)
            if usedTimes + self.count > maxTimes then
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("purifying_limitMax"),30)
                return
            end
        end
        if self.doType == 2 then
            local usedTimes = superEquipVoApi:getMasterWashTimes(self.typeFlag)
            local maxTimes = superEquipVoApi:getMasterWashMaxTimes(self.typeFlag)
            if usedTimes + self.count > maxTimes then
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("superEquip_master_wash_limitMax"),30)
                return
            end
        end

		self.oldLevel = accessoryVoApi:getSuccinct_level()
		local function callback(fn,data)
            local ret,sData = base:checkServerData(data)
            if ret==true then 
            	self.purifyingMenu:setVisible(false)
            	if self.timesLimit then
	            	self.timesLimit:setVisible(false)
	            end
	            self:refreshTimesAddBtn(false)
				self.endMenu:setVisible(true)
                if sData.data==nil then 
                  return
                end
                if sData.data.accessory then
                    accessoryVoApi:updateSuccinctData(sData.data.accessory)
                    self:refresh()
                end
                if sData.data.report then
                	self.report1=sData.data.report
                	self:initData()
                	self.tvNum=0
                	self.tv:reloadData()
                	self.loadingBar:setPercentage(0)
                	self.tv:runAction(self:getTvAction())
                end
            end
        end
        local award,num = self:getConsumeKeyAndNum()
        if award == nil then
            do return end
        end
        if award.key=="r4" then
            local r4 = playerVoApi:getR4()
            if num*self.count>r4 then
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("resourcelimit"),30)
                return
            end
        elseif award.key=="p8" then
            local shopProps = accessoryVoApi:getShopPropNum()
            if num*self.count>shopProps.p8 then
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("purifying_crystal_notenough"),30)
                return
            end 
             local propNum = {shopProps.p8-num*self.count,shopProps.p9,shopProps.p10}
            accessoryVoApi:setShopPropNum(propNum)
        elseif award.key=="p9" then
            
            local shopProps = accessoryVoApi:getShopPropNum()
            if num*self.count>shopProps.p9 then
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("purifying_crystal_notenough"),30)
                return
            end 
            local propNum = {shopProps.p8,shopProps.p9-num*self.count,shopProps.p10}
            accessoryVoApi:setShopPropNum(propNum) 
            
        elseif award.key=="p10" then
            
            local shopProps = accessoryVoApi:getShopPropNum()
            if num*self.count>shopProps.p10 then
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("purifying_crystal_notenough"),30)
                return
            end 
            local propNum = {shopProps.p8,shopProps.p9,shopProps.p10-num*self.count}
            accessoryVoApi:setShopPropNum(propNum)
           
        elseif award.key=="gems" then
            if playerVoApi:getGems()<num*self.count then
                GemsNotEnoughDialog(nil,nil,num*self.count-playerVoApi:getGems(),self.layerNum+1,num*self.count)
                return
            end 
        else
            local hadNum = bagVoApi:getItemNumId(award.id)
            if num*self.count>hadNum then
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("activity_newTech_pNotEnought"),30)
                return
	        end
        end
        if self.doType == 2 then
            local function masterWash(report)
                if report then 
                	self:refresh()
                    self.purifyingMenu:setVisible(false)
	            	if self.timesLimit then
		            	self.timesLimit:setVisible(false)
		            end
		            self:refreshTimesAddBtn(false)
					self.endMenu:setVisible(true)
	                self.report1=report
                	self:initData()
                	self.tvNum=0
                	self.tv:reloadData()
                	self.loadingBar:setPercentage(0)
                	self.tv:runAction(self:getTvAction())
                end
            end
            --超级装备大师洗练
            local numFlag 
            local timesTb = superEquipVoApi:getMasterAutoWashTimes()
            for i=1,SizeOfTable(timesTb) do
            	if self.count == timesTb[i] then
            		numFlag = i
            	end
            end
            if numFlag then
	            superEquipVoApi:masterWashAuto(self.itemVo.id,self.typeFlag,numFlag,self.typeTb,masterWash)
	        end
        elseif self.doType == 1 then
        	self.cellHeightTb = {}
            self.jldsLeftNum = nil --这些次后必然升级
			require "luascript/script/game/gamemodel/activity/acPjjlVoApi"
            if acPjjlVoApi:checkIsActiveStatus() and self.typeFlag == 3 then --选的大师
	            self.jldsLeftNum = acPjjlVoApi:getUpLeftNum()
	            print("jldsLeftNum ----------- " .. tostring(self.jldsLeftNum))
	        end
			socketHelper:accessoryPurifying(self.count,self.typeFlag,self.position,self.tankId,self.typeTb,callback)
	    end
	end
	local btnStr = ""
	if self.doType == 2 then
		btnStr = getlocal("superEquip_master_washAlso",{self.count})
	else
		btnStr = getlocal("purifying_also",{self.count})
	end
	local purifyingItem = GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall.png",btnPurifyingCallback,nil,btnStr,G_t5)
	local purifyingMenu=CCMenu:createWithItem(purifyingItem)
	purifyingMenu:setPosition(ccp(self.bgLayer:getContentSize().width/2,70))
	purifyingMenu:setTouchPriority(-(self.layerNum-1)*20-4)
	self.bgLayer:addChild(purifyingMenu)
	purifyingMenu:setVisible(false)
	self.purifyingMenu=purifyingMenu

	if (base.harmonyversion == 1 and self.doType == 1) or self.doType == 2 then
        local usedTimes
        local maxTimes
        if self.doType == 2 then
            usedTimes = superEquipVoApi:getMasterWashTimes(self.typeFlag)
            maxTimes = superEquipVoApi:getMasterWashMaxTimes(self.typeFlag)
        elseif self.doType == 1 and base.harmonyversion == 1 then
            usedTimes = accessoryVoApi:getSuccinct_nums(self.typeFlag)
            maxTimes = accessoryVoApi:getPurifyTimesByFlag(self.typeFlag)
        end
        if usedTimes and maxTimes then
	        local lastTimes = 0
	        if maxTimes > usedTimes then
	            lastTimes = maxTimes - usedTimes
	        end
	        self.timesLimit = GetTTFLabel("",20)
	        self.timesLimit:setAnchorPoint(ccp(0.5,0.5))
	        self.bgLayer:addChild(self.timesLimit)
	        self.timesLimit:setPosition(ccp(self.bgLayer:getContentSize().width/2,120))
	        self.timesLimit:setVisible(false)
	        purifyingMenu:setPosition(ccp(self.bgLayer:getContentSize().width/2,60))

	        local function clickAddTimes()
                if G_checkClickEnable()==false then
                    do return end
                else
                    base.setWaitTime=G_getCurDeviceMillTime()
                end
                PlayEffect(audioCfg.mouseClick)
                if accessoryVoApi:getPurifyAddTimesProp(self.typeFlag) == nil then
                    do return end
                end
                local needProp = accessoryVoApi:getPurifyAddTimesProp(self.typeFlag)
                if bagVoApi:getItemNumId(needProp.id) > 0 then
                    local function confirmHandler()
                        local function addCallBack()
                            self:refresh()
                            self:refreshTimesLimit()
                        end
                        accessoryVoApi:requestAddPurifyTimes(needProp,addCallBack)
                    end
                    local typeStr = ""
                    if self.typeFlag==1 then
                        typeStr = getlocal("purifying_common")
                    elseif self.typeFlag==2 then
                        typeStr = getlocal("purifying_expert")
                    else
                        typeStr = getlocal("purifying_master")
                    end
                    local promptStr = getlocal("accessoryPurify_addTimesPrompt",{needProp.name,typeStr,accessoryVoApi:getPurifyTimesPropCanAddNum(self.typeFlag)}) 
                    smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),confirmHandler,getlocal("dialog_title_prompt"),promptStr,nil,self.layerNum+1)
                else
                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("accessoryPurify_addTimesPrompt2",{needProp.name}),28)
                end
            end
            self.timesAddBtn = LuaCCSprite:createWithSpriteFrameName("newUI_plusBtn.png",clickAddTimes)
            self.timesAddBtn:setAnchorPoint(ccp(0,0.5))
            self.timesAddBtn:setTouchPriority(-(self.layerNum-1)*20-5)
            self.bgLayer:addChild(self.timesAddBtn)
            self:refreshTimesAddBtn(false)
	    end
    end


	local function endFunc()
		if G_checkClickEnable()==false then
		    do
		        return
		    end
		else
		    base.setWaitTime=G_getCurDeviceMillTime()
		end
		self.tv:stopAllActions()
		self.purifyingMenu:setVisible(true)

		self:refreshTimesLimit()

		self.endMenu:setVisible(false)
		self.report=self.report1
		self.tvNum=SizeOfTable(self.report1)+1
		local recordPoint = self.tv:getRecordPoint()
		recordPoint.y=0
		self.tv:reloadData()
		self.tv:recoverToRecordPoint(recordPoint)
		self:showUpdateDialog()
		self.loadingBar:setPercentage(100/self.count*SizeOfTable(self.report1))

		for i=1,6 do
			self["jiantouLinag" .. i]:setVisible(true)
			self["jiantouAn" .. i]:setVisible(false)
		end
	end
	local endItem = GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall.png",endFunc,nil,getlocal("gemCompleted"),G_t5)
	local endMenu=CCMenu:createWithItem(endItem)
	endMenu:setPosition(ccp(self.bgLayer:getContentSize().width/2,70))
	endMenu:setTouchPriority(-(self.layerNum-1)*20-4)
	self.bgLayer:addChild(endMenu)
	self.endMenu=endMenu


end

function begingPurifyingDialog2:initData()
	self.report={}
	self.jiantouLinag1:setVisible(false)
	self.jiantouLinag2:setVisible(false)
	self.jiantouLinag3:setVisible(false)
	self.jiantouLinag4:setVisible(false)
	self.jiantouLinag5:setVisible(false)
	self.jiantouAn1:setVisible(true)
	self.jiantouAn2:setVisible(true)
	self.jiantouAn3:setVisible(true)
	self.jiantouAn4:setVisible(true)
	self.jiantouAn5:setVisible(true)
end

function begingPurifyingDialog2:refreshTimesLimit()
	if self.timesLimit then
		self.timesLimit:setVisible(true)
		local usedTimes
	    local maxTimes
	    if self.doType == 2 then
	        usedTimes = superEquipVoApi:getMasterWashTimes(self.typeFlag)
	        maxTimes = superEquipVoApi:getMasterWashMaxTimes(self.typeFlag)
	    elseif self.doType == 1 then
	    	usedTimes = accessoryVoApi:getSuccinct_nums(self.typeFlag)
	        maxTimes = accessoryVoApi:getPurifyTimesByFlag(self.typeFlag)
	    end
	    if usedTimes and maxTimes then
	        local lastTimes = 0
	        if maxTimes > usedTimes then
	            lastTimes = maxTimes - usedTimes
	        end
	        local str
	        if self.doType == 2 then
	            str = getlocal("superEquip_master_washType"..self.typeFlag)
	            self.timesLimit:setString(getlocal("superEquip_master_wash_limitCurrent",{str,lastTimes}))
	        else
		        if self.typeFlag==1 then
		            str = getlocal("purifying_common")
		        elseif self.typeFlag==2 then
		            str = getlocal("purifying_expert")
		        else
		            str = getlocal("purifying_master")
		        end
		        self.timesLimit:setString(getlocal("purifying_limitCurrent",{str,lastTimes}))
		    end
	        if lastTimes == 0 then
	            self.timesLimit:setColor(G_ColorRed)
	        else
	            self.timesLimit:setColor(G_ColorWhite)
	        end
	        self:refreshTimesAddBtn(true)
	    end
	end
end

function begingPurifyingDialog2:refreshTimesAddBtn(hide)
    if self.timesAddBtn then
        self.timesAddBtn:setPosition(self.timesLimit:getPositionX()+self.timesLimit:getContentSize().width/2 + 10,self.timesLimit:getPositionY())
        if accessoryVoApi:getPurifyAddTimesProp(self.typeFlag) == nil then
            self.timesAddBtn:setVisible(false)
        else
        	self.timesAddBtn:setVisible(hide)
        end
    end
end

function begingPurifyingDialog2:getTvAction()
	local acArr=CCArray:create()
	for i=1,SizeOfTable(self.report1)+1 do
		local function showNextMsg()
			if self and self.tv then 
				if self.report1[i] then               
					table.insert(self.report,self.report1[i]) 
					self.loadingBar:setPercentage(100/self.count*i)
					if i>=self.percentTb[6] then
						self.jiantouLinag1:setVisible(true)
						self.jiantouLinag2:setVisible(true)
						self.jiantouLinag3:setVisible(true)
						self.jiantouLinag4:setVisible(true)
						self.jiantouLinag5:setVisible(true)
						self.jiantouLinag6:setVisible(true)
						self.jiantouAn1:setVisible(false)
						self.jiantouAn2:setVisible(false)
						self.jiantouAn3:setVisible(false)
						self.jiantouAn4:setVisible(false)
						self.jiantouAn5:setVisible(false)
						self.jiantouAn6:setVisible(false)
					elseif i>=self.percentTb[5] then
						self.jiantouLinag1:setVisible(true)
						self.jiantouLinag2:setVisible(true)
						self.jiantouLinag3:setVisible(true)
						self.jiantouLinag4:setVisible(true)
						self.jiantouLinag5:setVisible(true)
						self.jiantouLinag6:setVisible(false)
						self.jiantouAn1:setVisible(false)
						self.jiantouAn2:setVisible(false)
						self.jiantouAn3:setVisible(false)
						self.jiantouAn4:setVisible(false)
						self.jiantouAn5:setVisible(false)
						self.jiantouAn6:setVisible(true)
					elseif i>=self.percentTb[4] then
						self.jiantouLinag1:setVisible(true)
						self.jiantouLinag2:setVisible(true)
						self.jiantouLinag3:setVisible(true)
						self.jiantouLinag4:setVisible(true)
						self.jiantouLinag5:setVisible(false)
						self.jiantouLinag6:setVisible(false)
						self.jiantouAn1:setVisible(false)
						self.jiantouAn2:setVisible(false)
						self.jiantouAn3:setVisible(false)
						self.jiantouAn4:setVisible(false)
						self.jiantouAn5:setVisible(true)
						self.jiantouAn6:setVisible(true)
					elseif i>=self.percentTb[3] then
						self.jiantouLinag1:setVisible(true)
						self.jiantouLinag2:setVisible(true)
						self.jiantouLinag3:setVisible(true)
						self.jiantouLinag4:setVisible(false)
						self.jiantouLinag5:setVisible(false)
						self.jiantouLinag6:setVisible(false)
						self.jiantouAn1:setVisible(false)
						self.jiantouAn2:setVisible(false)
						self.jiantouAn3:setVisible(false)
						self.jiantouAn4:setVisible(true)
						self.jiantouAn5:setVisible(true)
						self.jiantouAn6:setVisible(true)
					elseif i>=self.percentTb[2] then
						self.jiantouLinag1:setVisible(true)
						self.jiantouLinag2:setVisible(true)
						self.jiantouLinag3:setVisible(false)
						self.jiantouLinag4:setVisible(false)
						self.jiantouLinag5:setVisible(false)
						self.jiantouLinag6:setVisible(false)
						self.jiantouAn1:setVisible(false)
						self.jiantouAn2:setVisible(false)
						self.jiantouAn3:setVisible(true)
						self.jiantouAn4:setVisible(true)
						self.jiantouAn5:setVisible(true)
						self.jiantouAn6:setVisible(true)
					elseif i>=self.percentTb[1] then
						self.jiantouLinag1:setVisible(true)
						self.jiantouLinag2:setVisible(false)
						self.jiantouLinag3:setVisible(false)
						self.jiantouLinag4:setVisible(false)
						self.jiantouLinag5:setVisible(false)
						self.jiantouLinag6:setVisible(false)
						self.jiantouAn1:setVisible(false)
						self.jiantouAn2:setVisible(true)
						self.jiantouAn3:setVisible(true)
						self.jiantouAn4:setVisible(true)
						self.jiantouAn5:setVisible(true)
						self.jiantouAn6:setVisible(true)
					end
				end
			     self.tvNum = i              
			     self.tv:insertCellAtIndex(i-1)
			     if i==SizeOfTable(self.report1)+1 then
			     	self.purifyingMenu:setVisible(true)
					self.endMenu:setVisible(false)
			     	self:showUpdateDialog()
			     end
			end
		end
		local callFunc1=CCCallFuncN:create(showNextMsg)
		local delay=CCDelayTime:create(0.5)

		acArr:addObject(delay)
		acArr:addObject(callFunc1)
	end
    local seq=CCSequence:create(acArr)
    return seq
end


function begingPurifyingDialog2:initTableView()
    self:initLayer()
    self:initData()
	local function callBack(...)
       return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    local height=0;
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.bgLayer:getContentSize().width-20,G_VisibleSizeHeight-460),nil)
    self.bgLayer:setTouchPriority(-(self.layerNum-1)*20-1)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    self.tv:setPosition(ccp(10,130))
    self.bgLayer:addChild(self.tv)
    self.tv:setMaxDisToBottomOrTop(120)
    self.tv:runAction(self:getTvAction())
end

function begingPurifyingDialog2:getCellHeight(idx)
	if self.cellHeightTb[idx+1] == nil then
		local height = 0
		if self.doType == 2 then --  超级装备的自动升级
	        if idx == SizeOfTable(self.report1) then
	    		height=360
	    	elseif self.report[idx+1][3] == 1 then
	    		height = 320
			else
				height = 200
	    	end
		else
			height = 150
	    	if idx == SizeOfTable(self.report1) then
	    		height = height + 110
	    	elseif self.report[idx+1][3] == 1 then
	    		height = height + 50
	    	elseif self.jldsLeftNum and self.jldsLeftNum == (idx+1)  then -- 这个地方要多显示一行话 配件精炼活动提示
	    		height = height + 50
	    	end
	    end
	    self.cellHeightTb[idx+1] = height
	end
    return self.cellHeightTb[idx+1]
end

function begingPurifyingDialog2:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        return self.tvNum
    elseif fn=="tableCellSizeForIndex" then
        return CCSizeMake(580,self:getCellHeight(idx))
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()
        if self.doType == 2 then
        	self:showCellForSuperEquipMaster(cell,idx)
        	do return cell end
        end

        if idx ~= SizeOfTable(self.report1) then
	        local bgSp=CCSprite:createWithSpriteFrameName("groupSelf.png")
	        bgSp:setAnchorPoint(ccp(0.5,1))
			bgSp:setScaleY(4)
			bgSp:setScaleX(730/bgSp:getContentSize().width)
			bgSp:setPosition(ccp(self.bgLayer:getContentSize().width/2,self:getCellHeight(idx)))
			cell:addChild(bgSp)

			local str
			if 	self.report[idx+1][3]==1 then
				str=getlocal("purifying_save_title",{idx+1})
			else
				str=getlocal("purifying_abandon_title",{idx+1})
			end
			local titleLb = GetTTFLabelWrap(str,25,CCSizeMake(400,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
			titleLb:setAnchorPoint(ccp(0.5,1))
			-- if 	self.report[idx+1][3]==1 then
				titleLb:setPosition(ccp(self.bgLayer:getContentSize().width/2,self:getCellHeight(idx)-20))
			-- else
			-- 	titleLb:setPosition(ccp(self.bgLayer:getContentSize().width/2,120))
			-- end
			cell:addChild(titleLb)

			local arrH1=self:getCellHeight(idx)-80
			local arrW1=40
			local arrH2=self:getCellHeight(idx)-120
			local arrW2=330
			local arrW3=self.bgLayer:getContentSize().width/2
			local arrH3=self:getCellHeight(idx)-170
			local arrStr1=self.report[idx+1][1][1]*100 .. "%%"
			local attribute1 = GetTTFLabel(getlocal("purifying_attribute1",{arrStr1}),25)
			attribute1:setAnchorPoint(ccp(0,0.5))
			attribute1:setPosition(arrW1,arrH1)
			cell:addChild(attribute1)

			local attribute3 = GetTTFLabel(getlocal("purifying_attribute3",{self.report[idx+1][1][3]}),25)
			attribute3:setAnchorPoint(ccp(0,0.5))
			attribute3:setPosition(arrW1,arrH2)
			cell:addChild(attribute3)

			local arrStr2=self.report[idx+1][1][2]*100 .. "%%"
			local attribute2 = GetTTFLabel(getlocal("purifying_attribute2",{arrStr2}),25)
			attribute2:setAnchorPoint(ccp(0,0.5))
			attribute2:setPosition(arrW2,arrH1)
			cell:addChild(attribute2)

			local attribute4 = GetTTFLabel(getlocal("purifying_attribute4",{self.report[idx+1][1][4]}),25)
			attribute4:setAnchorPoint(ccp(0,0.5))
			attribute4:setPosition(arrW2,arrH2)
			cell:addChild(attribute4)

			
			local attributeTb={}
			local changeTypeTb={}
			attributeTb[1]=attribute1
			attributeTb[2]=attribute2
			attributeTb[3]=attribute3
			attributeTb[4]=attribute4

			local oldTb = self.report[idx+1][1]
			local newTb = self.report[idx+1][2]
			for k,v in pairs(newTb) do
                changeTypeTb[k]=G_keepNumber(v-oldTb[k],4)
                local str
                if k==1 or k==2 then
                    str=changeTypeTb[k]*100 .. "%"
                else
                    str=G_keepNumber(changeTypeTb[k],2)
                end
                if changeTypeTb[k]>=0 then
                    str = "+" .. str
                else
                    str = str 
                end
                local changeLb = GetTTFLabel(str,20)
                if changeTypeTb[k]>=0 then
                     changeLb:setColor(G_ColorYellow)
                else
                     changeLb:setColor(G_ColorRed)
                end 
                changeLb:setAnchorPoint(ccp(0,0.5))                      
                attributeTb[k]:addChild(changeLb)
                changeLb:setPosition(attributeTb[k]:getContentSize().width+10,attributeTb[k]:getContentSize().height/2)
            end

            local gsAddLb
            if self.report[idx+1][3]==1 then
            	local oldStrong = math.ceil((self.report[idx+1][1][1]+self.report[idx+1][1][2])*800+(self.report[idx+1][1][3]+self.report[idx+1][1][4])*20)
				gsAddLb = GetTTFLabel(getlocal("accessory_gsAdd",{oldStrong}),25)
				gsAddLb:setAnchorPoint(ccp(0,0.5))
				cell:addChild(gsAddLb)

				local changeNum = G_keepNumber((self.report[idx+1][2][1]+self.report[idx+1][2][2]-self.report[idx+1][1][1]-self.report[idx+1][1][2])*800+(self.report[idx+1][2][3]+self.report[idx+1][2][4]-self.report[idx+1][1][3]-self.report[idx+1][1][4])*20,2)
				local str = changeNum
				if changeNum>=0 then
					str = "+" .. changeNum
				end
				local changeLb = GetTTFLabel(str,25)
				changeLb:setAnchorPoint(ccp(0,0.5))
				gsAddLb:addChild(changeLb)
				changeLb:setPosition(ccp(gsAddLb:getContentSize().width+10,gsAddLb:getContentSize().height/2))
				if changeNum<0 then
					changeLb:setColor(G_ColorRed)
				else
					changeLb:setColor(G_ColorYellow)
				end
				--精炼进度 加上一个描述 必然升级？？
				if self.jldsLeftNum and self.jldsLeftNum == (idx+1) then --这个有值要显示一句话
					G_addLb(gsAddLb, ccp( G_getPx(changeLb) + G_getW(changeLb) + 5, G_getH(gsAddLb) * 0.5 ), getlocal("ac_pjjl_record_up"), G_getLS(20,16), 
							{ fColor = G_PropertyColor21,  anchorCcp = ccp(0,0.5)})
					gsAddLb:setPosition(40, gsAddLb:getContentSize().height/2)
				else
					gsAddLb:setPosition(G_getLS(200,100),gsAddLb:getContentSize().height/2)
				end
			elseif self.jldsLeftNum and self.jldsLeftNum == (idx+1) then --这个有值要显示一句话
				gsAddLb = GetTTFLabel(getlocal("ac_pjjl_record_up"),G_getLS(20,16))
				gsAddLb:setAnchorPoint(ccp(0.5,0.5))
				cell:addChild(gsAddLb)
				gsAddLb:setPosition(arrW3, arrH3)
				gsAddLb:setColor(G_PropertyColor21)
			end

   --          if 	self.report[idx+1][3]==1 then
			-- 	local w=200
			-- 	attribute1:setPosition(w,140)
			-- 	attribute3:setPosition(w,80)
			-- 	attribute2:setPosition(w,110)
			-- 	attribute4:setPosition(w,50)
			-- 	gsAddLb:setPosition(w,20)
			-- end
		else
			local background=LuaCCScale9Sprite:createWithSpriteFrameName("newUI_bkg6.png",CCRect(9,9,2,2),function () end)
			background:setContentSize(CCSizeMake(self.bgLayer:getContentSize().width-60,250-5))
			background:setAnchorPoint(ccp(0.5,0))
			background:setPosition(ccp((self.bgLayer:getContentSize().width-60)/2+20,10))
			cell:addChild(background)
			local strSize2 = 80
			local subW=120
			local subW2=0
			local strSize3 = 22
		    if G_getCurChoseLanguage() =="cn" or G_getCurChoseLanguage() =="ko" or G_getCurChoseLanguage() =="ja" or G_getCurChoseLanguage() =="tw" then
		        strSize2 =30
		        subW =70
		        strSize3 =25
		    elseif G_getCurChoseLanguage() =="ar" then
		    	subW2=150
		    end
			
			local succinct = self.itemVo:getSuccinct()
			local arrStr1=self.report[1][1][1]*100 .. "%%"
			local arrStr1New=succinct[1]*100 .. "%"
			local attribute1 = GetTTFLabelWrap(getlocal("purifying_attribute1",{arrStr1}),strSize3,CCSizeMake(background:getContentSize().width*0.5,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
			attribute1:setPosition(background:getContentSize().width/2-subW-subW2,135)
			background:addChild(attribute1)

			local arrowSp = CCSprite:createWithSpriteFrameName("accessorySmeltArrow.png")
			arrowSp:setAnchorPoint(ccp(0,0.5))
			attribute1:addChild(arrowSp)
			arrowSp:setPosition(attribute1:getContentSize().width/2+80+subW2,attribute1:getContentSize().height/2)

			local attributeNew = GetTTFLabel(arrStr1New,25)
			attributeNew:setAnchorPoint(ccp(0,0.5))
			attributeNew:setPosition(arrowSp:getContentSize().width/2+strSize2,arrowSp:getContentSize().height/2)
			arrowSp:addChild(attributeNew)

			local attribute3 = GetTTFLabelWrap(getlocal("purifying_attribute3",{self.report[1][1][3]}),strSize3,CCSizeMake(300,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
			attribute3:setPosition(background:getContentSize().width/2-subW-subW2,65)
			background:addChild(attribute3)

			local arrowSp = CCSprite:createWithSpriteFrameName("accessorySmeltArrow.png")
			arrowSp:setAnchorPoint(ccp(0,0.5))
			attribute3:addChild(arrowSp)
			arrowSp:setPosition(attribute3:getContentSize().width/2+80+subW2,attribute3:getContentSize().height/2)

			local attributeNew = GetTTFLabel(succinct[3],25)
			attributeNew:setAnchorPoint(ccp(0,0.5))
			attributeNew:setPosition(arrowSp:getContentSize().width/2+strSize2,arrowSp:getContentSize().height/2)
			arrowSp:addChild(attributeNew)

			local arrStr1=self.report[1][1][2]*100 .. "%%"
			local arrStr1New=succinct[2]*100 .. "%"
			local attribute2 = GetTTFLabelWrap(getlocal("purifying_attribute2",{arrStr1}),strSize3,CCSizeMake(300,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
			attribute2:setPosition(background:getContentSize().width/2-subW-subW2,100)
			background:addChild(attribute2)

			local arrowSp = CCSprite:createWithSpriteFrameName("accessorySmeltArrow.png")
			arrowSp:setAnchorPoint(ccp(0,0.5))
			attribute2:addChild(arrowSp)
			arrowSp:setPosition(attribute2:getContentSize().width/2+80+subW2,attribute2:getContentSize().height/2)

			local attributeNew = GetTTFLabel(arrStr1New,25)
			attributeNew:setAnchorPoint(ccp(0,0.5))
			attributeNew:setPosition(arrowSp:getContentSize().width/2+strSize2,arrowSp:getContentSize().height/2)
			arrowSp:addChild(attributeNew)

			local attribute4 = GetTTFLabelWrap(getlocal("purifying_attribute4",{self.report[1][1][4]}),strSize3,CCSizeMake(300,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
			attribute4:setPosition(background:getContentSize().width/2-subW-subW2,30)
			background:addChild(attribute4)

			local arrowSp = CCSprite:createWithSpriteFrameName("accessorySmeltArrow.png")
			arrowSp:setAnchorPoint(ccp(0,0.5))
			attribute4:addChild(arrowSp)
			arrowSp:setPosition(attribute4:getContentSize().width/2+80+subW2,attribute4:getContentSize().height/2)

			local attributeNew = GetTTFLabel(succinct[4],25)
			attributeNew:setAnchorPoint(ccp(0,0.5))
			attributeNew:setPosition(arrowSp:getContentSize().width/2+strSize2,arrowSp:getContentSize().height/2)
			arrowSp:addChild(attributeNew)

			local gsStr = math.ceil((self.report[1][1][1]+self.report[1][1][2])*800+(self.report[1][1][3]+self.report[1][1][4])*20)
			local gsStrNew = math.ceil((succinct[1]+succinct[2])*800+(succinct[3]+succinct[4])*20)
			local accessoryGsAdd = GetTTFLabelWrap(getlocal("accessory_gsAdd",{gsStr}),strSize3,CCSizeMake(background:getContentSize().width*0.5,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
			accessoryGsAdd:setPosition(background:getContentSize().width/2-subW-subW2,170)
			background:addChild(accessoryGsAdd)

			local arrowSp = CCSprite:createWithSpriteFrameName("accessorySmeltArrow.png")
			arrowSp:setAnchorPoint(ccp(0,0.5))
			accessoryGsAdd:addChild(arrowSp)
			arrowSp:setPosition(accessoryGsAdd:getContentSize().width+10+subW2,accessoryGsAdd:getContentSize().height/2)

			local attributeNew = GetTTFLabel(gsStrNew,25)
			attributeNew:setAnchorPoint(ccp(0,0.5))
			attributeNew:setPosition(arrowSp:getContentSize().width/2+strSize2,arrowSp:getContentSize().height/2)
			arrowSp:addChild(attributeNew)

			local finalFruit = GetTTFLabelWrap(getlocal("purifying_final_fruit",{}),30,CCSizeMake(300,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
			finalFruit:setPosition(background:getContentSize().width/2,220)
			background:addChild(finalFruit)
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

function begingPurifyingDialog2:showCellForSuperEquipMaster(cell,idx)
	if idx ~= SizeOfTable(self.report1) then
        local bgSp=CCSprite:createWithSpriteFrameName("groupSelf.png")
        bgSp:setAnchorPoint(ccp(0.5,1))
		bgSp:setScaleY(4)
		bgSp:setScaleX(730/bgSp:getContentSize().width)
		cell:addChild(bgSp)

		local str
		if 	self.report[idx+1][3]==1 then
			bgSp:setPosition(ccp(self.bgLayer:getContentSize().width/2,280))
			str = getlocal("superEquip_master_wash_save",{idx+1})
		else
			bgSp:setPosition(ccp(self.bgLayer:getContentSize().width/2,190))
			str=getlocal("superEquip_master_wash_abandon",{idx+1})
		end
		local titleLb = GetTTFLabelWrap(str,25,CCSizeMake(400,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
		titleLb:setAnchorPoint(ccp(0.5,1))
		if 	self.report[idx+1][3]==1 then
			titleLb:setPosition(ccp(self.bgLayer:getContentSize().width/2,260))
		else
			titleLb:setPosition(ccp(self.bgLayer:getContentSize().width/2,170))
		end
		cell:addChild(titleLb)

		local arrH1=100
		local arrW1=40
		local arrH2=60
		local arrW2=330
		local arrH3=20
		local arrStr1=self.report[idx+1][1][1]*100 .. "%%"
		local arrStr2=self.report[idx+1][1][2]*100 .. "%%"
		local arrStr3=self.report[idx+1][1][3]*100 .. "%%"
		local arrStr4=self.report[idx+1][1][4]*100 .. "%%"
		local arrStr5=self.report[idx+1][1][5]*100 .. "%%"
		local arrStr6=self.report[idx+1][1][6]*100 .. "%%"
		--血量
		local attribute1 = GetTTFLabel(getlocal("superEquip_master_wash_1",{arrStr1}),25)
		attribute1:setAnchorPoint(ccp(0,0.5))
		attribute1:setPosition(arrW1,arrH1)
		cell:addChild(attribute1)
        --命中
		local attribute3 = GetTTFLabel(getlocal("superEquip_master_wash_3",{arrStr3}),25)
		attribute3:setAnchorPoint(ccp(0,0.5))
		attribute3:setPosition(arrW1,arrH2)
		cell:addChild(attribute3)
        --暴击
		local attribute5 = GetTTFLabel(getlocal("superEquip_master_wash_5",{arrStr5}),25)
		attribute5:setAnchorPoint(ccp(0,0.5))
		attribute5:setPosition(arrW1,arrH3)
		cell:addChild(attribute5)
        --攻击
		
		local attribute2 = GetTTFLabel(getlocal("superEquip_master_wash_2",{arrStr2}),25)
		attribute2:setAnchorPoint(ccp(0,0.5))
		attribute2:setPosition(arrW2,arrH1)
		cell:addChild(attribute2)

		--机动
		local attribute4 = GetTTFLabel(getlocal("superEquip_master_wash_4",{arrStr4}),25)
		attribute4:setAnchorPoint(ccp(0,0.5))
		attribute4:setPosition(arrW2,arrH2)
		cell:addChild(attribute4)

		--装甲
		local attribute6 = GetTTFLabel(getlocal("superEquip_master_wash_6",{arrStr6}),25)
		attribute6:setAnchorPoint(ccp(0,0.5))
		attribute6:setPosition(arrW2,arrH3)
		cell:addChild(attribute6)

		
		local attributeTb={}
		local changeTypeTb={}
		attributeTb[1]=attribute1
		attributeTb[2]=attribute2
		attributeTb[3]=attribute3
		attributeTb[4]=attribute4
		attributeTb[5]=attribute5
		attributeTb[6]=attribute6

		local oldTb = self.report[idx+1][1]
		local newTb = self.report[idx+1][2]
		for k,v in pairs(newTb) do
            changeTypeTb[k]=G_keepNumber(v-oldTb[k],4)
            local str = changeTypeTb[k]*100 .. "%"
            if changeTypeTb[k]>=0 then
                str = "+" .. str
            else
                str = str 
            end
            local changeLb = GetTTFLabel(str,20)
            if changeTypeTb[k]>=0 then
                 changeLb:setColor(G_ColorYellow)
            else
                 changeLb:setColor(G_ColorRed)
            end 
            changeLb:setAnchorPoint(ccp(0,0.5))                      
            attributeTb[k]:addChild(changeLb)
            changeLb:setPosition(attributeTb[k]:getContentSize().width+10,attributeTb[k]:getContentSize().height/2)
        end

        local gsAddLb
        if self.report[idx+1][3]==1 then
        	local oldStrong = superEquipVoApi:getWashStrongByAtt2(self.report[idx+1][1])
			gsAddLb = GetTTFLabel(getlocal("superEquip_master_washStrong",{oldStrong}),25)
			gsAddLb:setAnchorPoint(ccp(0,0.5))
			cell:addChild(gsAddLb)
            local newStrong = superEquipVoApi:getWashStrongByAtt2(self.report[idx+1][2])
			local changeNum = G_keepNumber(newStrong - oldStrong,2)
			local masterData = superEquipVoApi:getSEMasterData(self.itemVo.id)
			local finalS = masterData:getWashStrong() -- 最终的训练强度
			local realChangeNum = G_keepNumber(finalS - oldStrong,2) -- 实际应该加的训练强度的值
			local str = changeNum
			if changeNum>=0 then
				str = "+" .. math.min(changeNum, realChangeNum) 
			end
			local changeLb = GetTTFLabel(str,25)
			changeLb:setAnchorPoint(ccp(0,0.5))
			gsAddLb:addChild(changeLb)
			changeLb:setPosition(ccp(gsAddLb:getContentSize().width+10,gsAddLb:getContentSize().height/2))
			if changeNum<0 then
				changeLb:setColor(G_ColorRed)
			else
				changeLb:setColor(G_ColorYellow)
			end

		end

        if 	self.report[idx+1][3]==1 then
			local w=200
			attribute1:setPosition(w,200)
			attribute2:setPosition(w,170)
			attribute3:setPosition(w,140)
			attribute4:setPosition(w,110)
			attribute5:setPosition(w,80)
			attribute6:setPosition(w,50)
			gsAddLb:setPosition(w,20)
		end
	else --  最终结果
		local background=LuaCCScale9Sprite:createWithSpriteFrameName("newUI_bkg6.png",CCRect(9,9,2,2),function () end)
		background:setContentSize(CCSizeMake(self.bgLayer:getContentSize().width-60,350))
		background:setAnchorPoint(ccp(0.5,0))
		background:setPosition(ccp((self.bgLayer:getContentSize().width-60)/2+20,10))
		cell:addChild(background)
		local strSize2 = 80
		local subW=120
		local subW2=0
		local strSize3 = 22
	    if G_getCurChoseLanguage() =="cn" or G_getCurChoseLanguage() =="ko" or G_getCurChoseLanguage() =="ja" or G_getCurChoseLanguage() =="tw" then
	        strSize2 =30
	        subW =70
	        strSize3 =25
	    elseif G_getCurChoseLanguage() =="ar" then
	    	subW2=150
	    end
        local masterData = superEquipVoApi:getSEMasterData(self.itemVo.id)
        local succinct = masterData:getSuccinct()
        local startY = 40
	    for i=6,1,-1 do
	    	local arrStr=self.report[1][1][i]*100 .. "%%"
			local arrStrNew=succinct[i]*100 .. "%"
			local attribute1 = GetTTFLabelWrap(getlocal("superEquip_master_wash_"..i,{arrStr}),strSize3,CCSizeMake(background:getContentSize().width*0.5,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
			attribute1:setPosition(background:getContentSize().width/2-subW-subW2,startY)
			background:addChild(attribute1)

			local arrowSp1 = CCSprite:createWithSpriteFrameName("accessorySmeltArrow.png")
			arrowSp1:setAnchorPoint(ccp(0,0.5))
			attribute1:addChild(arrowSp1)
			arrowSp1:setPosition(attribute1:getContentSize().width/2+80+subW2,attribute1:getContentSize().height/2)

			local attributeNew = GetTTFLabel(arrStrNew,25)
			attributeNew:setAnchorPoint(ccp(0,0.5))
			attributeNew:setPosition(arrowSp1:getContentSize().width/2+strSize2,arrowSp1:getContentSize().height/2)
			arrowSp1:addChild(attributeNew)
			startY = startY + 40
	    end
        
		local gsStr = superEquipVoApi:getWashStrongByAtt2(self.report[1][1])
		local gsStrNew = masterData:getWashStrong()
		
		local accessoryGsAdd = GetTTFLabelWrap(getlocal("superEquip_master_washStrong",{gsStr}),strSize3,CCSizeMake(background:getContentSize().width*0.5,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
		accessoryGsAdd:setPosition(background:getContentSize().width/2-subW-subW2,startY)
		background:addChild(accessoryGsAdd)

		local arrowSp2 = CCSprite:createWithSpriteFrameName("accessorySmeltArrow.png")
		arrowSp2:setAnchorPoint(ccp(0,0.5))
		accessoryGsAdd:addChild(arrowSp2)
		arrowSp2:setPosition(accessoryGsAdd:getContentSize().width+10+subW2,accessoryGsAdd:getContentSize().height/2)

		local attributeNew = GetTTFLabel(gsStrNew,25)
		attributeNew:setAnchorPoint(ccp(0,0.5))
		attributeNew:setPosition(arrowSp2:getContentSize().width/2+strSize2,arrowSp2:getContentSize().height/2)
		arrowSp2:addChild(attributeNew)

		local finalFruit = GetTTFLabelWrap(getlocal("purifying_final_fruit",{}),30,CCSizeMake(300,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
		finalFruit:setPosition(background:getContentSize().width/2,background:getContentSize().height - 20)
		background:addChild(finalFruit)
	end
end

function begingPurifyingDialog2:getConsume()
	if self.doType == 1 then
	    local position = tonumber(string.sub(self.position,2))
	    local priceTb = succinctCfg.price[position]
	    local price = priceTb[self.typeFlag]
	    local award = FormatItem(price)
	    return award[1]
	elseif self.doType == 2 then
        return superEquipVoApi:getMasterWashCost(self.typeFlag)
	end
	return nil
end

function begingPurifyingDialog2:getConsumeKeyAndNum()
    local award = self:getConsume()
    local num=0
    if self.doType == 1 and award then
	    local level = accessoryVoApi:getSuccinct_level()
	    if award.key=="r4" then
	        if level < succinctCfg.privilege_5 then
	            num=award.num
	        elseif level < succinctCfg.privilege_10 then
	            num=award.num*0.9
	        else
	            num=award.num*0.8
	        end
	        --精炼消耗石油降低x%（消耗类）
            local addNum=G_addBuff("b28") or 0
            num=num*(1-addNum)
	    elseif award.key=="p8" then       
	        if level < succinctCfg.privilege_7 then
	            num=award.num
	        elseif level < succinctCfg.privilege_11 then
	            num=award.num*0.9
	        else
	            num=award.num*0.8
	        end
	    elseif award.key=="p9" then
	        if level < succinctCfg.privilege_7 then
	            num=award.num
	        elseif level < succinctCfg.privilege_11 then
	            num=award.num*0.9
	        else
	            num=award.num*0.8
	        end
	    elseif award.key=="p10" then       
	       if level < succinctCfg.privilege_7 then
	            num=award.num
	        elseif level < succinctCfg.privilege_11 then
	            num=award.num*0.9
	        else
	            num=award.num*0.8
	        end
	    elseif award.key=="gems" then
	       if level < succinctCfg.privilege_8 then
	            num=award.num
	        else
	            num=award.num*0.9
	        end
	    end
	elseif self.doType == 2 and award then
        num = award.num
	end
    return award,num
end	

function begingPurifyingDialog2:close(hasAnim)
    if self.tvNum ~= SizeOfTable(self.report1)+1 then
    	return
    else
    	self:close2(hasAnim)
        -- self:purifyingClose()
    end
end

function begingPurifyingDialog2:purifyingClose()
	do return end
    if self.isCloseing==true then
        do return end
    end
    if self.isCloseing==false then
        self.isCloseing=true
    end

    if hasAnim==nil then
        hasAnim=true
    end
    base.allShowedCommonDialog=base.allShowedCommonDialog-1
    for k,v in pairs(base.commonDialogOpened_WeakTb) do
         if v==self then
             v=nil
             base.commonDialogOpened_WeakTb[k]=nil
         end
    end
    if base.allShowedCommonDialog<0 then
        base.allShowedCommonDialog=0
    end
    local function realClose()
        return self:realClose()
    end
    -- if base.allShowedCommonDialog==0 and storyScene.isShowed==false then
    if base.allShowedCommonDialog==0 and storyScene.isShowed==false and battleScene.isBattleing==false then
                if portScene.clayer~=nil then
                    if sceneController.curIndex==0 then
                        portScene:setShow()
                    elseif sceneController.curIndex==1 then
                        mainLandScene:setShow()
                    elseif sceneController.curIndex==2 then
                        worldScene:setShow()
                    end
                    mainUI:setShow()
                end
    end
     
    local time=0.3
    if newGuidMgr.curStep==19 then
      time=0;
    end
    local fc= CCCallFunc:create(realClose)
    local moveTo=CCMoveTo:create((hasAnim==true and time or 0),CCPointMake(G_VisibleSize.width/2,-self.bgLayer:getContentSize().height))
    local acArr=CCArray:create()
    acArr:addObject(moveTo)
    acArr:addObject(fc)
    local seq=CCSequence:create(acArr)
    self.bgLayer:runAction(seq)    
end

function begingPurifyingDialog2:showUpdateDialog()
	if self.doType == 1  then
		local level = accessoryVoApi:getSuccinct_level()
	    if level~=self.oldLevel then
	         require "luascript/script/game/scene/gamedialog/purifying/purifyingSmallUpdateDialog2"
	        local smallDialog=purifyingSmallUpdateDialog2:new(self.oldLevel)
	        smallDialog:init(self.layerNum+1,self.parent,getlocal("upgradeBuild"))
	    end
	end
end

function begingPurifyingDialog2:refresh()
	self.parent:refresh()
end

function begingPurifyingDialog2:showCompleted()
    G_hideAllCommonDialog(self)
end

function begingPurifyingDialog2:dispose()
	base:removeFromNeedRefresh(self) --停止刷新
	G_displayAllCommonDialog()
	self.jiantouLinag1=nil
	self.jiantouLinag2=nil
	self.jiantouLinag3=nil
	self.jiantouLinag4=nil
	self.jiantouLinag5=nil
	self.jiantouLinag6=nil
	self.jiantouAn1=nil
	self.jiantouAn2=nil
	self.jiantouAn3=nil
	self.jiantouAn4=nil
	self.jiantouAn5=nil
	self.jiantouAn6=nil
	self.parent = nil
	self.report1=nil
	self.itemVo=nil
	self.count = nil
	self.typeFlag = nil
	self.typeTb=nil
	self.position=nil
	self.tankId=nil
	self.oldLevel=nil
	CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("public/acMingjiangjiantou.plist")
end
