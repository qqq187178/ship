--添砖加瓦之页签3，维修任务
acTzjwTab3 = commonDialog:new()
function acTzjwTab3:new(parentDialog)
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    self.parentDialog = parentDialog
    return nc
end

function acTzjwTab3:initTableView()
    local version = acTzjwVoApi:getVersion( )
    self.version = version
    if(self.bgLayer == nil)then
        return
    end
    if self.closeBtn then
        self.closeBtn:setVisible(false)
    end
    if self.closeBtnItem then
        self.closeBtnItem:setEnabled(false)
    end
    if self.panelLineBg then
        self.panelLineBg:setVisible(false)
    end
    self.bgLayer:setOpacity(0)
    self.titleLabel:setPosition(G_VisibleSizeWidth / 2, G_VisibleSizeHeight - self:getYPos(140))

    local bigBgStr = "acAnniversary3_big_bg.png"
    local bgSpStr = "public/tzjw/ac_tzjw_bigBg1.jpg"
    local topSpStr = "ac_tzjw_bar_top3.jpg"
    local exitBtnStr1 = "acAnniversary3_exit1.png"
    local exitBtnStr2 = "acAnniversary3_exit2.png"
    local btnPicStr = "new_info_btn.png"
    local btnPicDownStr = "new_info_btn_down.png"
    local infoScale = 0.8
    local infoStr = "ac_tzjw_sub3_info"
    local bigBgRect = CCRect(303, 65, 2, 136)
    if version > 1 then
        bigBgStr = "acAnniversary3_big_bg_v"..version..".png"
        bgSpStr = "public/tzjw/ac_tzjw_bigBg1_v"..version..".jpg"
        topSpStr = "ac_tzjw_bar_top3_v"..version..".jpg"
        exitBtnStr1 = "acAnniversary3_exit1_v"..version..".png"
        exitBtnStr2 = "acAnniversary3_exit2_v"..version..".png"
        btnPicStr="ai_info.png"
        btnPicDownStr="ai_info_down.png"
        infoScale = 1.5
        infoStr = "ac_tzjw_sub3_info_v"..version.."_"
    end
    if version == 3  or version == 4 then
        infoScale = 1
        bgSpStr = "public/tzjw/ac_tzjw_bigBg1_v3.jpg"
        btnPicStr = "new_info_btn.png"
        btnPicDownStr = "new_info_btn_down.png"
        bigBgStr = "acAnniversary3_big_bg_v3.png"
        exitBtnStr1 = "acAnniversary3_exit1_v3.png"
        exitBtnStr2 = "acAnniversary3_exit1_v3.png"
        topSpStr = "ac_tzjw_bar_top3_v3.jpg"
        bigBgRect = CCRect(303, 115, 2, 1)
        self.titleLabel:setPosition(G_VisibleSizeWidth / 2, G_VisibleSizeHeight - self:getYPos(125))
        self.titleLabel:setColor(ccc3(35,35,42))
    end
    
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    self.bigBg = LuaCCScale9Sprite:createWithSpriteFrameName(bigBgStr, bigBgRect, function()end)
    self.bigBg:setContentSize(CCSizeMake(610, 810))
    self.bigBg:setAnchorPoint(ccp(0.5, 1))
    self.bigBg:setPosition(ccp(G_VisibleSizeWidth / 2, G_VisibleSizeHeight - self:getYPos(100)))
    self.bgLayer:addChild(self.bigBg)

    local bgSp = CCSprite:create(bgSpStr)
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    bgSp:setAnchorPoint(ccp(0.5,0))
    bgSp:setPosition(self.bigBg:getContentSize().width*0.5,8)
    self.bigBg:addChild(bgSp)

    local topSp = LuaCCSprite:createWithSpriteFrameName(topSpStr,function()end)
    topSp:setTouchPriority(-(self.layerNum-1)*20-3)
    topSp:setAnchorPoint(ccp(0.5,1))
    topSp:setPosition(G_VisibleSizeWidth*0.5,self.bigBg:getPositionY()-64)
    self.bgLayer:addChild(topSp)

    local fontSize = G_getLS(20,18)

    local timeTitleLb = GetTTFLabelWrap(getlocal("activity_timeLabel")..acTzjwVoApi:getTimeStr(),fontSize,CCSizeMake(topSp:getContentSize().width-40,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    timeTitleLb:setAnchorPoint(ccp(0.5,0.5))
    timeTitleLb:setPosition(ccp(topSp:getContentSize().width*0.5,topSp:getContentSize().height - 20))
    topSp:addChild(timeTitleLb)

    G_addInfoBtn(topSp, self.layerNum, ccp(topSp:getContentSize().width - 10,topSp:getContentSize().height - 10), 2, infoStr,{touchNum=5, scale=infoScale, anchorCcp=ccp(1,1),paramTb={{},{}},childNum=1,btnPic=btnPicStr,btnPicDown=btnPicDownStr})
    
    
    local function exitCallback()
        PlayEffect(audioCfg.mouseClick)
        self:close()
    end
    local exitBtn = GetButtonItem(exitBtnStr1, exitBtnStr2, exitBtnStr1, exitCallback, 6, "", 22, 7)
    exitBtn:setAnchorPoint(ccp(0.5, 0.5))
    exitBtn:setScale(1.3)
    local exitMenu = CCMenu:createWithItem(exitBtn)
    exitMenu:setTouchPriority(-(self.layerNum - 1) * 20 - 8)
    exitMenu:setPosition(ccp(G_VisibleSizeWidth - 70, G_VisibleSizeHeight - self:getYPos(135)))
    self.bgLayer:addChild(exitMenu, 1)

    local propItem1,propItem2 = acTzjwVoApi:getPropCfg()

    self.pNumTb=acTzjwVoApi:getPropNumTb()
    
    local tvH = topSp:getPositionY() - topSp:getContentSize().height
    local costIconSize = 40
    local costIcon1 = CCSprite:createWithSpriteFrameName(propItem1.pic)
    costIcon1:setScale(costIconSize/math.max(costIcon1:getContentSize().width,costIcon1:getContentSize().height))
    costIcon1:setAnchorPoint(ccp(0,0.5))
    costIcon1:setPosition(ccp(topSp:getPositionX() +  topSp:getContentSize().width * 0.5 - 120 - costIconSize*2,tvH + 17))
    self.bgLayer:addChild(costIcon1,2)

    local costIcon2 = CCSprite:createWithSpriteFrameName(propItem2.pic)
    costIcon2:setScale(costIconSize/math.max(costIcon2:getContentSize().width,costIcon2:getContentSize().height))
    costIcon2:setAnchorPoint(ccp(0,0.5))
    costIcon2:setPosition(ccp(topSp:getPositionX() +  topSp:getContentSize().width * 0.5 - 60 - costIconSize,tvH + 17))
    self.bgLayer:addChild(costIcon2,2)

    local hadNumLb1 = GetTTFLabel(FormatNumber(self.pNumTb[1]),fontSize)
    hadNumLb1:setAnchorPoint(ccp(0,0.5))
    hadNumLb1:setPosition(ccp(costIcon1:getPositionX()+costIconSize-5,costIcon1:getPositionY()))
    self.bgLayer:addChild(hadNumLb1,2)
    hadNumLb1:setTag(10)

    local hadNumLb2 = GetTTFLabel(FormatNumber(self.pNumTb[2]),fontSize)
    hadNumLb2:setAnchorPoint(ccp(0,0.5))
    hadNumLb2:setPosition(ccp(costIcon2:getPositionX()+costIconSize-5,costIcon2:getPositionY()))
    self.bgLayer:addChild(hadNumLb2,2)
    hadNumLb2:setTag(11)

    if version>1 then
        local costIconBg = LuaCCScale9Sprite:createWithSpriteFrameName("ac_tzjw_barBlackBg.png",CCRect(170,34,1,1),function ( ) end)
        costIconBg:setContentSize(CCSizeMake(costIconBg:getContentSize().width+45,costIconBg:getContentSize().height))
        -- costIcon2:setScale(self.costIconSize/math.max(costIcon2:getContentSize().width,costIcon2:getContentSize().height))
        costIconBg:setAnchorPoint(ccp(1,0.5))
        costIconBg:setPosition(ccp(topSp:getPositionX() +  topSp:getContentSize().width/2,tvH + 17))
        self.bgLayer:addChild(costIconBg,1)
    end
    
    self.showTaskList = acTzjwVoApi:getTaskShowList()
    local tvY = self.bigBg:getPositionY() - self.bigBg:getContentSize().height + 10
    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd = LuaEventHandler:createHandler(callBack)
    self.tv = LuaCCTableView:createWithEventHandler(hd, CCSizeMake(G_VisibleSizeWidth,tvH - tvY), nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 3)
    self.tv:setAnchorPoint(ccp(0, 0))
    self.tv:setPosition(0, tvY)
    self.tv:setMaxDisToBottomOrTop(120)
    self.bgLayer:addChild(self.tv)
end

function acTzjwTab3:eventHandler(handler, fn, idx, cel)
    if fn == "numberOfCellsInTableView" then
        if self.showTaskList then
            return SizeOfTable(self.showTaskList)
        end
        return 0
    elseif fn == "tableCellSizeForIndex" then
        local cellHeight = 155
        if self.version>1 and self.version==2 then
            cellHeight = 145
        end
        return CCSizeMake(G_VisibleSizeWidth, cellHeight)
    elseif fn == "tableCellAtIndex" then
        local cell = CCTableViewCell:new()
        cell:autorelease()
        local showData = self.showTaskList[idx+1]
        if showData then
            local info=acTzjwVoApi:getTaskRewardItemCfg(showData[1])
            if info then
                local infoType = info[1].type
                local infoNum = SizeOfTable(info)--任务总层数
                local infoData,getNum = acTzjwVoApi:getTaskDataByType(infoType)
                local curInfoCfg = info[math.min(getNum+1,infoNum)]
                local showReward = FormatItem(curInfoCfg.reward,nil,true)
                local cellH=150

                local cellBg
                local titleColor = G_ColorBlue
                local fontColor = G_ColorWhite
                local getItemStr1 = "common_cb_btn.png"
                local getItemStr2 = "common_cb_btnDown.png"
                local gap = 0
                local numLbHgap = 0
                local numLbWgap = 0
                if self.version>1 and self.version == 2 then
                    fontColor = ccc3(26,55,34)
                    getItemStr1 = "newYear_btn_yellow.png"
                    getItemStr2 = "newYear_btnDown_yellow.png"
                    cellH=140
                    gap = 20
                    numLbHgap = 25
                    numLbWgap = 10
                    titleColor = G_ColorWhite
                    if infoType == "gb" then
                        cellBg = CCSprite:createWithSpriteFrameName("ac_tzjw_cellBg3.png")
                        titleColor = ccc3(80,52,30)
                    else
                        cellBg = CCSprite:createWithSpriteFrameName("ac_tzjw_cellBg2.png")
                    end
                elseif self.version == 3 then
                    cellH=141
                    getItemStr1 = "ac_common_btn15.png"
                    getItemStr2 = "ac_common_btn16.png"
                    gap = 10
                    titleColor = G_ColorWhite
                    cellBg = LuaCCScale9Sprite:createWithSpriteFrameName("ac_tzjw_cellBg5.png", CCRect(58, 95, 1, 1), function () end)
                    cellBg:setContentSize(CCSizeMake(G_VisibleSizeWidth-60, cellH))
                else
                    cellBg = LuaCCScale9Sprite:createWithSpriteFrameName("common_cellBkg.png", CCRect(12, 12, 96, 96), function () end)
                    cellBg:setContentSize(CCSizeMake(G_VisibleSizeWidth-60, cellH))
                end
                cellBg:setAnchorPoint(ccp(0.5, 0))
                cellBg:setPosition(G_VisibleSizeWidth*0.5,5)
                cell:addChild(cellBg)

                local fontSize = G_getLS(20,18)

                local numLb = GetTTFLabel(getlocal("ac_tzjw_task_num",{getNum,infoNum}),fontSize)
                if numLb:getContentSize().width > 200 then
                    numLb=GetTTFLabelWrap(getlocal("ac_tzjw_task_num",{getNum,infoNum}),fontSize,CCSizeMake(200,0),kCCTextAlignmentRight,kCCVerticalTextAlignmentTop)
                end
                numLb:setAnchorPoint(ccp(1,1))
                numLb:setPosition(ccp(cellBg:getContentSize().width-10-numLbWgap,cellH-10-numLbHgap))
                cellBg:addChild(numLb)
                numLb:setColor(fontColor)

                
                local params = {infoData}
                if curInfoCfg.value1 then
                    params = {math.min(infoData,curInfoCfg.value1),curInfoCfg.value1}
                end
                -- 针对第type=2的任务，value2=船的类型（0=全部类型，1=战列舰，2=潜艇，3=护卫舰，4=航母），value3=船的等级（如5=5级及以上等级的船））
                if curInfoCfg.value2 then
                    local nameStr
                    if(curInfoCfg.value2==1)then
                        nameStr=getlocal("tanke")
                    elseif(curInfoCfg.value2==2)then
                        nameStr=getlocal("jianjiche")
                    elseif(curInfoCfg.value2==3)then
                        nameStr=getlocal("zixinghuopao")
                    elseif(curInfoCfg.value2==4)then
                        nameStr=getlocal("huojianche")
                    else
                        nameStr=getlocal("tacLottery_shipType_any")
                    end
                    table.insert(params,nameStr)
                end
                if curInfoCfg.value3 then
                    table.insert(params,getlocal("serverCompetition_ship_color_"..G_shipColorMap[curInfoCfg.value3]))
                end

                local descLb=GetTTFLabelWrap(getlocal("ac_tzjw_task_"..infoType,params),fontSize,CCSizeMake(cellBg:getContentSize().width-numLb:getContentSize().width-15,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
                descLb:setAnchorPoint(ccp(0,1))
                descLb:setPosition(ccp(10+gap,cellH - 10))
                cellBg:addChild(descLb, 2)

                -- 任务名下面的背景
                if self.version == 3 then
                    G_addSp(cellBg, ccp(gap,cellH - 5), "ac_tzjw_titleBg.png", {anchorCcp=ccp(0, 1), childNum = 1})
                end

                descLb:setColor(titleColor)


                local btnY = (cellH - 10 - descLb:getContentSize().height) * 0.5
                if showReward then
                    local function checkTvScroll()
                        if self.tv:getScrollEnable() == true and self.tv:getIsScrolled() == false then
                            return true
                        else
                            return false
                        end
                    end
                    local iconX = 50+gap
                    for k,v in pairs(showReward) do
                      local icon,iconScale=G_getItemIcon(v,80,true,self.layerNum,checkTvScroll,nil,nil,nil,nil,true)
                      icon:setTouchPriority(-(self.layerNum-1)*20-2)
                      icon:setAnchorPoint(ccp(0.5,0.5))
                      icon:setPosition(iconX,btnY)
                      cellBg:addChild(icon)
                      iconX = iconX + 90
                    end
                end

                local function getBackCall()
                    self:updateUI()
                end
                local btnStr
                local btnEnabled = false
                local function getFun(tag,object)
                    if self.tv:getScrollEnable() == true and self.tv:getIsScrolled() == false then
                        if G_checkClickEnable() == false then
                            do
                                return
                            end
                        else
                            base.setWaitTime = G_getCurDeviceMillTime()
                        end
                        PlayEffect(audioCfg.mouseClick)
                        local infoData,getNum = acTzjwVoApi:getTaskDataByType(infoType)
                        if getNum < infoNum and infoData >= curInfoCfg.value1 then
                            acTzjwVoApi:getTaskReward(tag,getBackCall)
                        else
                            if infoType == "login" then

                            else
                                G_goToDialog(infoType,2,true)
                            end
                        end
                    end
                end
                if getNum >= infoNum then
                    btnStr = getlocal("taskCompleted")
                    btnEnabled = false
                elseif infoData >= curInfoCfg.value1 then
                    if self.version>1 and self.version==2 then
                        getItemStr1 = "newYear_btn_blue.png"
                        getItemStr2 = "newYear_btnDown_blue.png"
                    elseif self.version == 3 then
                        getItemStr1 = "ac_common_btn17.png"
                        getItemStr2 = "ac_common_btn18.png"
                    end
                    btnStr = getlocal("daily_scene_get")
                    btnEnabled = true
                else
                    if infoType == "login" then
                        btnStr = getlocal("daily_scene_get")
                        btnEnabled = false
                    else
                        btnStr = getlocal("activity_heartOfIron_goto")
                        btnEnabled = true
                    end
                end
                local getItem=GetButtonItem(getItemStr1,getItemStr2,getItemStr2,getFun,showData[1],btnStr,G_getLS(20,14))
                getItem:setAnchorPoint(ccp(0.5,0.5))
                getItem:setEnabled(btnEnabled)
                local getMenu=CCMenu:createWithItem(getItem)
                getMenu:setTouchPriority(-(self.layerNum-1)*20-2)
                getMenu:setPosition(cellBg:getContentSize().width-90,btnY)
                cellBg:addChild(getMenu)
            end
        end
        return cell
    elseif fn == "ccTouchBegan" then
        self.isMoved = false
        return true
    elseif fn == "ccTouchMoved" then
        self.isMoved = true
    elseif fn == "ccTouchEnded" then
    end
end

function acTzjwTab3:getYPos(s4)
    local yPosOffset = 0
    if G_isIphone5() == true or G_isIphoneX() == true then
        yPosOffset = 1136 - 960
    end
    return s4 + yPosOffset / 2
end

function acTzjwTab3:hideMainUI()
end

function acTzjwTab3:updateUI()
    self.pNumTb=acTzjwVoApi:getPropNumTb()
    local hadNumLb1 = tolua.cast(self.bgLayer:getChildByTag(10),"CCLabelTTF")
    local hadNumLb2 = tolua.cast(self.bgLayer:getChildByTag(11),"CCLabelTTF")
    if hadNumLb1 then
        hadNumLb1:setString(FormatNumber(self.pNumTb[1]))
    end
    if hadNumLb2 then
        hadNumLb2:setString(FormatNumber(self.pNumTb[2]))
    end
    self.showTaskList = acTzjwVoApi:getTaskShowList()
    if self.tv then
        self.tv:reloadData()
    end
    if self.parentDialog then
        self.parentDialog:update()
    end
end

function acTzjwTab3:dispose()
    self.showTaskList = nil
    self.parentDialog = nil
    self.bigBg = nil
    self.pNumTb = nil
    self.tv = nil
end
