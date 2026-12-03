--crazytankFuncAreaDialog
--[[
	功能开启奖励
]]

local crazytankFuncAreaDialog = class("crazytankFuncAreaDialog", smallDialog:new() )

function crazytankFuncAreaDialog:dispose()
    G_rp("public/crazytank/crazytank_funcAreaImage", 1)
    G_rp("public/yellowFlicker",1,true)
    crazytankVoApi:removeShowedDialog(self)
	self = nil
end


function crazytankFuncAreaDialog:ctor(layerNum)
    crazytankVoApi:addShowedDialog(self)

    G_ap("public/crazytank/crazytank_funcAreaImage", 1, true)
    G_ap("public/yellowFlicker", 1, true)

    self.isTouch=false
    self.isUseAmi=nil
    self.layerNum = layerNum 

    self.bgSize = CCSizeMake(546, 835)
    local titleStr = getlocal("crazytank_FuncAreaAwardTitle")
    local function closeCallBack()
        self:close()
    end

    self.bgLayer=G_CreateCrazytank_SmallDialog1(self.bgSize, {titleStr}, handler(self, self.close) , self.layerNum,{addBlackBg = true})
    self.dialogLayer=CCLayer:create()


    self:show()

    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(self.bgLayer,2);
    self.dialogLayer:setTouchPriority(-(self.layerNum-1)*20-1)
    self.dialogLayer:setBSwallowsTouches(true);

    sceneGame:addChild(self.dialogLayer,self.layerNum)

    local showList = crazytankVoApi:getShowFuncAreaAwardListTb()
    self.showList = showList
    self.showListNum = SizeOfTable(self.showList)

    local height = G_getH(self.bgLayer) - 64
    local tvSize = CCSizeMake(G_getW(self.bgLayer), height)
    local cellSize = CCSizeMake( G_getW(self.bgLayer),  156)
    --普通
	self.tv = G_createTableView(tvSize, self.showListNum, cellSize, handler(self, self.tableCellAtIndex) )
    self.tv:setAnchorPoint(ccp(0, 0))
    self.tv:setPosition(0, 10)
    self.tv:setMaxDisToBottomOrTop(100)
    self.tv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 4)
    self.bgLayer:addChild(self.tv)

    self:addForbidSp()
end

function crazytankFuncAreaDialog:addForbidSp()
	G_addScale9Sp2(self.bgLayer,ccp(self.bgSize.width * 0.5,self.bgSize.height),"BlackBg.png",CCRect(2,2,2,2),self.bgSize,{layerNum = self.layerNum,anchorCcp=ccp(0.5,0), opacity = 0,callFun=function()
		self:close()
	end})
	G_addScale9Sp2(self.bgLayer,ccp(self.bgSize.width * 0.5,0),"BlackBg.png",CCRect(2,2,2,2),self.bgSize,{layerNum = self.layerNum,anchorCcp=ccp(0.5,1), opacity = 0,callFun=function()
		self:close()
	end})
end

function crazytankFuncAreaDialog:tableCellAtIndex(cell, cSizeOld, idx, cellCount)
	local index = idx + 1
	local info = self.showList[index]
	local cSize = CCSizeMake(cSizeOld.width,cSizeOld.height - 3)

	local cellBg = G_addScale9Sp2(cell, ccp(cSize.width * 0.5, cSize.height * 0.5) , "crazytank_funcAreaCellBg.png", CCRect(4, 4, 1, 1),CCSizeMake(cSize.width - 20, cSize.height), { layerNum = self.layerNum, anchorCcp = Anchor.MiddleCenter, callFun = function()
					        if G_checkClickEnable() == false then
					            do return end
					        else
					            base.setWaitTime = G_getCurDeviceMillTime()
					        end
					        --PlayEffect(audioCfg.mouseClick)

                            if self.tv and self.tv:getIsScrolled() then return end
					        if info.unReward and not info.locked then
					        	local function socketOverHandl( ... )
					        		local showList = crazytankVoApi:getShowFuncAreaAwardListTb()
								    self.showList = showList

								    eventDispatcher:dispatchEvent("crazytank.dialog.refresh", {action = "treasurebox_refresh"})
					                eventDispatcher:dispatchEvent("crazytank.dialog.refresh", {action = "resources"})

					        		local recordPoint=self.tv:getRecordPoint()
									self.tv:reloadData()
									self.tv:recoverToRecordPoint(recordPoint)
					        	end
					        	-- print("click info.type---->>>>",info.type)
					        	crazytankVoApi:socketFuncAreaAward(socketOverHandl,info.type)
					        end
    					end})
	-- print("addSp info.type---->>>>",info.type)
	G_addSp3(cellBg,ccp(cSize.width - 20,cSize.height * 0.5),"crazytank_funcArea_t"..info.type..".png",{anchorCcp=ccp(1,0.5),zorder=1})

	G_addLb(cellBg,ccp(25,133),getlocal("crazytank_FuncAreaAward_tile"..info.type),G_getLS(24,20),{anchorCcp=ccp(0,0.5),fColor=G_ColorBlack,bold=true})
    
    local descLb = LabelTTFWrapWithOutline:create(getlocal("crazytank_FuncAreaAward_des"..info.type), G_getLS(18, 16), true, G_ColorWhite, G_ColorBlack, CCSizeMake(cSize.width - 200, 0), {h = kCCTextAlignmentLeft, v = kCCVerticalTextAlignmentTop})
    descLb:setAnchorPoint(ccp(0, 1))
    descLb:setPosition(ccp(25, 110))
    cellBg:addChild(descLb, 2)

	local fmtAward = crazytankVoApi:FormatItem(info.re)[1]
    -- print("type---->>>>",info.type, fmtAward)
    -- G_dayin(fmtAward)
    local isize = 54
    local icon,iconScale
    local icon = G_getItemIcon2(fmtAward, isize, true, self.layerNum, function ( ... )
        if fmtAward.type == "ce" then
            local eqlsit1 = crazytankVoApi:getCfg().eqlsit1
            local eAttributes = G_clone(eqlsit1[fmtAward.key])
            local lv = eAttributes.lv
            local ra =  eAttributes.ra
                  eAttributes.lv = nil
                  eAttributes.ra = nil
            local equip = crazytankVoApi:formatAEquip(fmtAward.key, lv, ra, eAttributes)

            local crazytankSmallDialog = G_requireLua("game/scene/gamedialog/crazytank/crazytankSmallDialog")
            crazytankSmallDialog:showEquipAttributesDetailDialog(equip, self.layerNum + 1, true)
        else
            return true--G_showNewPropInfo(self.layerNum + 1, true, true, nil, fmtAward, nil, nil, nil, nil, true)
        end
    end, {isNumShow = false, priority = -(self.layerNum - 1) * 20 - 4})
    icon:setTouchPriority(-(self.layerNum-1) * 20 - 2)
    icon:setAnchorPoint(ccp(0, 0.5))
    icon:setPosition(25,cSize.height * 0.22 - 5)
    cell:addChild(icon,2)

    local numLb=GetTTFLabel("x"..FormatNumber(fmtAward.num),16)
    numLb:setAnchorPoint(ccp(1,0))
    numLb:setPosition( G_getW(icon) - 6, 6)


    if fmtAward.type == "ce" then
        local level = crazytankVoApi:getCfg().eqlsit1[fmtAward.key].lv
        numLb:setString(getlocal("fightLevel", {level}))
    end

    icon:addChild(numLb,4)

    local numBg=LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRect(2,2,2,2),function ()end)
    numBg:setAnchorPoint(ccp(1,0))
    numBg:setContentSize(CCSizeMake(numLb:getContentSize().width*numLb:getScale()+5,numLb:getContentSize().height*numLb:getScale()-3))
    numBg:setPosition(ccp(icon:getContentSize().width-5,5))
    numBg:setOpacity(150)
    icon:addChild(numBg,3)

    G_addScale9Sp2(cellBg,ccp(cSize.width * 0.5 -10,cSize.height * 0.22 - 5),"crazytank_funcAreaWhiteBg.png",CCRect(10,10,1,1),CCSizeMake(cSize.width - 20, 54), { layerNum = self.layerNum, anchorCcp = Anchor.MiddleCenter, opacity = 26})

	if not info.unReward and not info.locked then
		-- print("gray---->>>>>",info.locked)
		local flag, unlockTaskId = crazytankVoApi:isFuncOpen(info.fid)
	    if not flag then
	        if unlockTaskId then
	            local task = crazytankVoApi:getCurTask()
	            local id = crazytankVoApi:getTaskCfg(task[1]).id
	            

	            G_addLb(cell,ccp(90,cSize.height * 0.22 - 5),getlocal("crazytank_funcopen_tip", {unlockTaskId - id + 1}),G_getLS(18,16),{anchorCcp=ccp(0,0.5),outLine=true,lineTb={G_ColorYellowPro,G_ColorBlack}})
	        end
	    end
	elseif info.unReward then
        local tipSp = G_addSp3(cell,ccp(cSize.width * 0.23, cSize.height * 0.22 - 5),"crazytank_funcAreaGreenTipBg.png",{anchorCcp=ccp(0.5,0.5),zorder = 11,opacity = 0})
		G_addLb(tipSp,getCenterPoint(tipSp),getlocal("canReward"),G_getLS(18,16),{anchorCcp=ccp(0.5,0.5),outLine=true,lineTb={G_ColorGreen,G_ColorBlack}})

        G_addRectFlicker2(icon, isize / 112 + 0.2, isize / 112 + 0.2, 111, "y", nil, 10)
	end

	if info.locked then
		local blackSp = G_addScale9Sp2(cell,ccp(25,cSize.height * 0.22 - 5),"BlackBg.png",CCRect(2,2,2,2),CCSizeMake(54,54),{layerNum = self.layerNum,anchorCcp=ccp(0,0.5),zorder = 3, opacity = 150,})
		local tipSp = G_addSp3(cell,ccp(cSize.width * 0.23, cSize.height * 0.22 - 5),"crazytank_funcAreaGreenTipBg.png",{anchorCcp=ccp(0.5,0.5),zorder = 11,opacity = 0})

		G_addLb(tipSp,getCenterPoint(tipSp),getlocal("activity_hadReward"),G_getLS(18,16),{anchorCcp=ccp(0.5,0.5),outLine=true,lineTb={G_ColorYellowPro,G_ColorBlack}})

	end
end

return crazytankFuncAreaDialog