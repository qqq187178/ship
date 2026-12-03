--玩法整合抽奖结果或扫荡结果小面板
playResultDialog=newSmallDialog:new()

function playResultDialog:new(resultType,resultTb)
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.tv = nil
    nc.resultType=resultType--1抽奖结果 2扫荡结果
    nc.resultTb = resultTb--结果内容
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/expeditionImage.plist")--远征积分
    return nc
end

function playResultDialog:initContent()

    local function close()
        PlayEffect(audioCfg.mouseClick)
        return self:close()
    end

    local sureBtn=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall.png",close,1,getlocal("ok"),24,11)
    local sureMenu=CCMenu:createWithItem(sureBtn)
    sureMenu:setPosition(ccp(self.dialogWidth/2,63))
    sureMenu:setTouchPriority(-(self.layerNum-1)*20-8)
    self.bgLayer:addChild(sureMenu)

    local tvY = 105
    local tvH = self.dialogHeight - tvY - 50
    local function tvCallBack(...)
        return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(tvCallBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.dialogWidth, tvH),nil)--4是上下间隔
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    self.tv:setPosition(ccp(0, tvY))
    self.bgLayer:addChild(self.tv)
    self.tv:setMaxDisToBottomOrTop(80)

    -- 防止点穿
    local touchBlockTop=G_addScale9Sp(self.bgLayer, ccp(self.dialogWidth/2, tvY + tvH), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(self.dialogWidth, G_SH), {anchorCcp=ccp(0.5,0), childNum=1, layerNum=self.layerNum, opacity=0, touchNum=7})
    local touchBlockBottom=G_addScale9Sp(self.bgLayer, ccp(self.dialogWidth/2, tvY), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(self.dialogWidth, G_SH), {anchorCcp=ccp(0.5,1), childNum=1, layerNum=self.layerNum, opacity=0, touchNum=7})

end


function playResultDialog:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        return SizeOfTable(self.resultTb)
    elseif fn=="tableCellSizeForIndex" then
        local resultData = self.resultTb[idx+1]
        if resultData then
            local rewardTb={}
            if resultData.contect then
                rewardTb = resultData.contect or {}
            end
            local descLb=GetTTFLabelWrap(resultData.msg or "",G_t15,CCSizeMake(self.dialogWidth - 20,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
            if SizeOfTable(rewardTb) > 0 then
                if resultData.title == "armorMatrix" and resultData.armorYh~=0 then
                    return CCSizeMake(self.dialogWidth,10 + math.ceil(SizeOfTable(rewardTb)/5) * 120 + 37 + descLb:getContentSize().height+30)
                end
                return CCSizeMake(self.dialogWidth,10 + math.ceil(SizeOfTable(rewardTb)/5) * 120 + 37 + descLb:getContentSize().height)
            else
                return CCSizeMake(self.dialogWidth,50 + 37 + descLb:getContentSize().height)
            end
        end
        return CCSizeMake(self.dialogWidth,10)
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local resultData = self.resultTb[idx+1]
        if resultData then
            local totalW = self.dialogWidth
            local totalH = 10 + 37--描述文字上20空间
            local iconSize = 120 --奖励图标上下空间
            local num = 5--1行显示的奖励图标数量

            local descLb=GetTTFLabelWrap(resultData.msg or "",G_t5,CCSizeMake(totalW - 20,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
            descLb:setColor(G_weakWarningColor) 
            totalH = totalH + descLb:getContentSize().height 
            
            local rewardTb=resultData.contect or {}
            if SizeOfTable(rewardTb) > 0 then
                totalH = totalH + math.ceil(SizeOfTable(rewardTb)/num) * iconSize
            else
                totalH = totalH + 40
            end

            local posX,posY =totalW/2,totalH
            if resultData.title == "armorMatrix" and resultData.armorYh~=0 then
                posY = posY + 30
            end

            local cellBg = G_addScale9Sp(cell, ccp(posX, posY), "newUI_bkg6.png", CCRect(14,14,1,1), CCSizeMake(self.dialogWidth-15, posY-5), {anchorCcp=ccp(0.5,1), childNum=0})

            local titleBg=CCSprite:createWithSpriteFrameName("newUI_titleBkg3.png")
            titleBg:setAnchorPoint(ccp(0.5,1))
            titleBg:setPosition(ccp(G_getW(cellBg)/2, G_getH(cellBg)))
            cellBg:addChild(titleBg)

            local titleLb = GetTTFLabel(getlocal(resultData.title),G_getLS(20, 16))
            titleLb:setAnchorPoint(ccp(0.5,0.5))
            titleLb:setPosition(titleBg:getContentSize().width/2,titleBg:getContentSize().height/2)
            titleBg:addChild(titleLb)
            
            posY = posY - titleBg:getContentSize().height - 10
            descLb:setAnchorPoint(ccp(0.5,1))
            descLb:setPosition(posX,posY)
            cell:addChild(descLb) 
    
            local space = (totalW-40)/num
            if SizeOfTable(rewardTb) > 0 then
                posY = posY - descLb:getContentSize().height - iconSize * 0.5
                local index = 1
                local iconW = 80
                local interval = 20
                local showNum = math.min(SizeOfTable(rewardTb), num)
                local iconBeginX = (totalW - showNum*iconW - (showNum-1)*interval)/2 + iconW/2
                for k,v in pairs(rewardTb) do
                    local icon=G_getItemIcon(v,iconW,true,self.layerNum,nil,nil,nil,nil,nil,nil,nil,nil,nil,true)
                    icon:setTouchPriority(-(self.layerNum-1)*20-2)
                    local iconX = iconBeginX + ((k%showNum == 0 and showNum or k%showNum) - 1) * (iconW + interval)
                    icon:setPosition(ccp(iconX,posY))
                    cell:addChild(icon, 1)

                    if resultData.title == "armorMatrix" then
                        local lvLb = tolua.cast(icon:getChildByTag(2001),"CCLabelTTF")
                        if lvLb then
                            lvLb:setString("")
                        end
                        local lvBkg = tolua.cast(icon:getChildByTag(2001),"CCSprite")
                        if lvBkg then
                            lvBkg:setVisible(false)
                        end
                    end

                    -- 数量标签
                    G_addLb(cell, ccp(iconX+iconW/2-5, posY-iconW/2+5), "x"..FormatNumber(v.num), 20, {anchorCcp=ccp(1,0), childNum=2})

                    if index == num then
                        index = 1
                        posY = posY - iconSize
                    else
                        index = index + 1
                    end
                end
                if resultData.title == "armorMatrix" and resultData.armorYh~=0 then
                    posY = 10
                    local descLb = GetTTFLabelWrap(getlocal("armorMatrix_yhdesc"),G_t15,CCSizeMake(G_SW-200,0),kCCVerticalTextAlignmentCenter,kCCVerticalTextAlignmentBottom)
                    descLb:setAnchorPoint(ccp(0.5,0))
                    descLb:setPosition(ccp(totalW/2,posY-5))
                    descLb:setColor(G_attributeColor)
                    cell:addChild(descLb)
                end
            elseif resultData.title == "alliance_technology" then
                
            else
                posY = 10
                local noLb = GetTTFLabel(getlocal("activity_fqdzz_tab3_no_reward"),G_getLS(20, 18))
                noLb:setAnchorPoint(ccp(0.5,0))
                noLb:setPosition(ccp(totalW/2,posY))
                cell:addChild(noLb, 1)
            end
        end
        return cell
    elseif fn=="ccTouchBegan" then
        return true
    elseif fn=="ccTouchMoved" then
    elseif fn=="ccTouchEnded"  then
    end
end


function playResultDialog:disposeOther()
    CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("public/expeditionImage.plist")
    CCTextureCache:sharedTextureCache():removeTextureForKey("public/expeditionImage.png")

    self.resultType = nil
    self.resultTb = nil
end
