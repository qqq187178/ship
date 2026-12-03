acXpdhTab1 = commonDialog:new()
function acXpdhTab1:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    return nc
end

function acXpdhTab1:init(layerNum, parent)
    self.bgLayer = CCLayer:create()
    self.layerNum = layerNum
    self.parent = parent
    self.selAcc = {}
    
    local function callBack()    
        self:initTableView()     
    end
    accessoryVoApi:refreshData(callBack)
    return self.bgLayer
end

function acXpdhTab1:initTableView()
    
    self.cfg=acXpdhVoApi:getResolveListCfgForShow()

    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd = LuaEventHandler:createHandler(callBack)
    self.tv = LuaCCTableView:createWithEventHandler(hd, CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight-340-80), nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 3)
    self.tv:setAnchorPoint(ccp(0, 0))
    self.tv:setPosition(0, 80)
    self.tv:setMaxDisToBottomOrTop(120)
    self.bgLayer:addChild(self.tv)

    self:updateUI()
end

function acXpdhTab1:eventHandler(handler, fn, idx, cel)
    if fn == "numberOfCellsInTableView" then
        if self.cfg then
            return SizeOfTable(self.cfg)
        end
        return 0
    elseif fn == "tableCellSizeForIndex" then
        return CCSizeMake(G_VisibleSizeWidth, 140)
    elseif fn == "tableCellAtIndex" then
        local cell = CCTableViewCell:new()
        cell:autorelease()

        local version,cfgIdx = acXpdhVoApi:getVersion()

        local info=self.cfg[idx+1]

        local cellH=130
        local backSprie = LuaCCScale9Sprite:createWithSpriteFrameName("avt_infoBg.png",CCRect(79, 43, 1, 1), function () end)
        backSprie:setContentSize(CCSizeMake(G_VisibleSizeWidth-60, cellH))
        backSprie:setAnchorPoint(ccp(0.5, 0))
        backSprie:setPosition(G_VisibleSizeWidth*0.5,5)
        cell:addChild(backSprie)
        
        local iconSize = 100
        local fontSize = G_getLS(20,18)
    
        local rewardItem = FormatItem(info.r)[1]
        local hadNum = 0
        local selAccessory = nil
        if acXpdhVoApi:getTypes() == 2 then
            if rewardItem.type == "p" then
                hadNum = bagVoApi:getItemNumId(rewardItem.id)
            elseif rewardItem.type == "am" then
                hadNum = armorMatrixVoApi:getArmorMatrixInfo().exp
            elseif rewardItem.type == "e" then
                hadNum = accessoryVoApi:getPropNums()[rewardItem.key]
            elseif rewardItem.type == "r" then
                hadNum = alienTechVoApi:getAlienResByType(rewardItem.key)
            end
        elseif acXpdhVoApi:getTypes() == 3 then
            hadNum = accessoryVoApi:getAccNums(rewardItem.key,true)
            local tempRank = 99
            local tempLv = 99
            for k, v in pairs(accessoryVoApi:getAccessoryBag()) do
                if v:getType() == rewardItem.key then
                    if v.rank < tempRank then
                        self.selAcc[idx] = v
                        tempRank = v.rank
                        selAccessory = v
                    elseif v.rank == tempRank then
                        if v.lv < tempLv then
                            self.selAcc[idx] = v
                            tempLv = v.lv
                            selAccessory = v
                        end
                    end
                end
            end
        else
            hadNum = bagVoApi:getItemNumId(rewardItem.id)
        end

        local function checkTvScroll()
            if self.tv:getScrollEnable() == true and self.tv:getIsScrolled() == false then
                return true
            else
                return false
            end
        end
        local rewardSp,scale=G_getItemIcon(rewardItem,iconSize,true,self.layerNum,checkTvScroll)
        rewardSp:setTouchPriority(-(self.layerNum-1)*20-2)
        rewardSp:setAnchorPoint(ccp(0.5,0.5))
        rewardSp:setPosition(ccp(70,cellH * 0.5))
        backSprie:addChild(rewardSp)
        -- G_addRectFlicker(rewardSp,1.4,1.4)

        local numLabel=GetTTFLabel("x"..FormatNumber(hadNum),fontSize)
        numLabel:setAnchorPoint(ccp(1,0))
        numLabel:setPosition(rewardSp:getContentSize().width-10,5)
        rewardSp:addChild(numLabel,1)
        numLabel:setScale(1/scale)

        local nameBg=CCSprite:createWithSpriteFrameName("avt_serverBg.png")
        nameBg:setAnchorPoint(ccp(0,1))
        nameBg:setPosition(120,rewardSp:getPositionY() + iconSize * 0.5)
        backSprie:addChild(nameBg)

        local nameLb=GetTTFLabelWrap(rewardItem.name,fontSize,CCSizeMake(backSprie:getContentSize().width-350,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
        nameLb:setAnchorPoint(ccp(0,0.5))
        nameLb:setPosition(ccp(10,nameBg:getContentSize().height * 0.5))
        nameBg:addChild(nameLb)

        local btnStr = getlocal("decompose")
        if version > 1 then
            btnStr = getlocal("activity_xpdh_btn1_v"..version)
        end

        local function resolveFun()
            if self.tv:getScrollEnable() == true and self.tv:getIsScrolled() == false then
                if G_checkClickEnable() == false then
                    do
                        return
                    end
                else
                    base.setWaitTime = G_getCurDeviceMillTime()
                end
                PlayEffect(audioCfg.mouseClick)
                local resolveNum = 0
                local function requestBackFun(fn,data)
                    local ret,sData=base:checkServerData(data)
                    if ret==true and sData.data.xpdh then
                        acXpdhVoApi:updateData(sData.data.xpdh)

                        G_dadian2("ac_xpdh_re_"..info.index,resolveNum)

                        if sData.data.reward then
                            FormatItem2(sData.data.reward,false,true)
                        end
                        if sData.data.alien then
                            alienTechVoApi:setTechData(sData.data.alien)
                        end
                        if self.costGem then
                            playerVoApi:setGems(playerVoApi:getGems()-self.costGem)
                            self.costGem = nil
                        end
                        self:updateUI()
                    end
                end
                local function sureFun(rNum)
                    local cost = nil
                    local itemCost = nil
                    local num = acXpdhVoApi:getResolveTimesById(info.index)
                    if num >= info.count then
                        cost = info.cost * rNum
                        itemCost = rewardItem.num * rNum
                    end
                    resolveNum = rNum
                    if itemCost and hadNum < itemCost then
                        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("notenoughprop"),30)
                        return
                    elseif cost and cost > playerVoApi:getGems() then
                        local function buyGems()
                            if G_checkClickEnable()==false then
                                do return end
                            end
                            self.parent:close()
                            vipVoApi:showRechargeDialog(self.layerNum+1)
                        end
                        smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),buyGems,getlocal("dialog_title_prompt"),getlocal("alliance_createAllianceNoGem"),nil,self.layerNum+1,nil,nil,nil,getlocal("activity_heartOfIron_goto"),getlocal("cancel"))
                        do return end
                    end
                    self.costGem = cost
                    local aid = nil
                    if selAccessory and selAccessory.id then
                        aid = selAccessory.id
                    end
                    if cost then
                        local function sureFun1()
                            socketHelper:xpdh_resolve(aid,info.index,rNum,cost,requestBackFun)
                        end
                        smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),sureFun1,getlocal("dialog_title_prompt"),getlocal("activity_xpdh_hint",{cost}),nil,self.layerNum+1,nil,nil,nil,getlocal("confirm"),getlocal("cancel"))
                    else
                        socketHelper:xpdh_resolve(aid,info.index,rNum,cost,requestBackFun)
                    end
                end

                local num = acXpdhVoApi:getResolveTimesById(info.index)
                if true then--num < info.count
                    local isCostGem = false
                    local td = acXpdhResolveDialog:new()
                    local maxNum=math.min(math.floor(hadNum/rewardItem.num),info.count - num)
                    if num >= info.count then
                        isCostGem = true
                        maxNum=acXpdhVoApi:getGemMaxNum()
                    end
                    if acXpdhVoApi:getTypes() == 3 then
                        local function tempFun()
                            sureFun(1)
                        end
                        accessoryVoApi:showSmallDialog(self.layerNum+1,1,selAccessory,self.bgLayer,nil,nil,1,true,tempFun)
                    else
                        td:init(info,1,self.layerNum+1,sureFun,maxNum,isCostGem)
                    end
                else
                    local errorStr
                    local types = acXpdhVoApi:getTypes()
                    if types == 1 then
                        if version > 1 then
                            errorStr = getlocal("ac_xpdh_resolveError_v"..version)
                        else
                            errorStr = getlocal("ac_xpdh_resolveError")
                        end     
                    else
                        if version > 1 then
                            errorStr = getlocal("ac_xpdh_resolveError".."_"..types.."_v"..version)
                        else
                            errorStr = getlocal("ac_xpdh_resolveError".."_"..types)
                        end
                    end
                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),errorStr,30)
                end
            end
        end
        local resolveItemPic1 = "ac_hzdl_btn1.png"
        local resolveItemPic2 = "ac_hzdl_btn2.png"
        local num = acXpdhVoApi:getResolveTimesById(info.index)
        if num >= info.count then--无分解次数
            resolveItemPic1 = "ac_hzdl_btn3.png"
            resolveItemPic2 = "ac_hzdl_btn4.png"
        end
        local resolveItem=GetButtonItem(resolveItemPic1,resolveItemPic2,resolveItemPic2,resolveFun,nil,btnStr,G_getLS(20,14))
        resolveItem:setAnchorPoint(ccp(0.5,0.5))
        local resolveMenu=CCMenu:createWithItem(resolveItem)
        resolveMenu:setPosition(backSprie:getContentSize().width-100,cellH*0.35)
        resolveMenu:setTouchPriority(-(self.layerNum-1)*20-2)
        backSprie:addChild(resolveMenu)

        if info.count and info.count > 0 then
            local num = acXpdhVoApi:getResolveTimesById(info.index)
            local timesStr = getlocal("ac_xpdh_resolveTimes",{num,info.count})
            if version > 1 then
                -- timesStr = getlocal("ac_xpdh_resolveTimes_v"..version,{num,info.count})
            end
            local timesLb=GetTTFLabelWrap(timesStr,fontSize,CCSizeMake(200,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentBottom)
            timesLb:setAnchorPoint(ccp(0.5,0))
            timesLb:setPosition(resolveMenu:getPositionX(),resolveMenu:getPositionY()+resolveItem:getContentSize().height * 0.5 + 10)
            backSprie:addChild(timesLb)

            if num >= info.count then--无分解次数
                timesLb:setColor(G_ColorRed)
                -- resolveItem:setEnabled(false)
            end
        end

        if hadNum < rewardItem.num then--无可分解道具
            resolveItem:setEnabled(false)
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

function acXpdhTab1:updateUI()
    if self.tv then
        self.cfg=acXpdhVoApi:getResolveListCfgForShow()
        local recordPoint=self.tv:getRecordPoint()
        self.tv:reloadData()
        self.tv:recoverToRecordPoint(recordPoint)
    end
    -- accessoryVoApi:refreshData()
end

function acXpdhTab1:dispose()
    self.cfg = nil
    self.parent = nil
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
end
