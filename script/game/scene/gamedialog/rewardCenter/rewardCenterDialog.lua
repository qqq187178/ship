rewardCenterDialog={}

function rewardCenterDialog:new()
    local nc={
            bgLayer,
        }
    setmetatable(nc,self)
    self.__index=self
    self.layerNum=0
    self.curPage=1
    self.maxNum=1
    self.rewardNumLb=nil
    self.listNum=0
    self.pageLb=nil
    self.awardIndex=0;
    -- CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/superWeapon/superWeaponTmp.plist")
    -- 引力失常的plist
    G_ap("boatImage/mainUi/activity/speedupDiscImage")
    G_ap("public/rewardCenter/rewardCenterImage")
    -- 新军团战的plist
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/allianceWar2/allianceWar2.plist")


    return nc
end

--设置对话框里的tableView
function rewardCenterDialog:initTableView(layerNum)
    -- CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/bubbleImage.plist")
    self.layerNum=layerNum
    self.maxNum=rewardCenterVoApi:getMaxNum()
    local function touch( ... )
        
    end
    local capInSet = CCRect(130, 50, 1, 1)
	local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("ui2022_rewardCenterBg.png",capInSet,touch)
    self.bgSize = CCSizeMake(dialogBg:getContentSize().width,dialogBg:getContentSize().height)
    self.bgLayer=dialogBg
    self.bgLayer:setPosition(getCenterPoint(sceneGame))
    dialogBg:setTouchPriority(-(self.layerNum-1)*20-2)
    -- self.layerNum=self.layerNum+1

    -- 翻页start
    self:initPageBtn()
    -- 翻页end

    local titleSize = 38
    if G_getCurChoseLanguage()~="cn" and G_getCurChoseLanguage()~="ja" then
        titleSize = 23
    end
    -- 标题文本 奖励中心
    local rewardLb=GetTTFLabel(getlocal("ui2022_rewardCenter"),titleSize)
    rewardLb:setPosition(430,self.bgSize.height-80)
    dialogBg:addChild(rewardLb,1)

    local subTitleLb=GetTTFLabelWrap(getlocal("rewardCenterSubTitle"),G_getLS(20,16),CCSizeMake(340, 0),kCCTextAlignmentRight,kCCVerticalTextAlignmentBottom)
    subTitleLb:setPosition(self.bgSize.width-15,dialogBg:getContentSize().height-240)
    subTitleLb:setAnchorPoint(ccp(1,0))
    dialogBg:addChild(subTitleLb,2)

    -- 奖励数量
    self.rewardNumLb=GetTTFLabel("x"..tostring(rewardCenterVoApi:getTotalRewarNum()),26)
    self.rewardNumLb:setAnchorPoint(ccp(1,0.5))
    self.rewardNumLb:setPosition(ccp(dialogBg:getContentSize().width-15,subTitleLb:getPositionY()+subTitleLb:getContentSize().height+30))
    dialogBg:addChild(self.rewardNumLb,2)

    local rewardNumIcon = CCSprite:createWithSpriteFrameName("ui2022_rewardCenterBox.png");
    -- local iconScale = 50/rewardNumIcon:getContentSize().width
    -- rewardNumIcon:setScale(iconScale)
    rewardNumIcon:setAnchorPoint(ccp(1,0.5));
    rewardNumIcon:setPosition(self.rewardNumLb:getPositionX()-self.rewardNumLb:getContentSize().width-10,self.rewardNumLb:getPositionY())
    dialogBg:addChild(rewardNumIcon,2)

    -- 全部领取
    local function getAllRewardHandler()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        local function getRewadCallback(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true then
                if sData and sData.data and sData.data.accessory then
                    accessoryVoApi:onRefreshData(sData.data.accessory)
                end
                if sData and sData.data.success and SizeOfTable(sData.data.success)>0 then
                    rewardCenterVoApi:deleteSuccessAllRewardItem(sData.data.success)
                    local rewardStr=getlocal("rewardCenterGetAllSuccess")
                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),rewardStr ,30)
                end
                if sData and sData.data.fail and SizeOfTable(sData.data.fail)>0 then
                    rewardCenterVoApi:deleteFailAllRewardItem(sData.data.fail)
                end
                if rewardCenterVoApi:getIsMore()== true and rewardCenterVoApi:isHasReward()==false then
                    local function sendMoreHandler(fn,data)
                        local ret,sData=base:checkServerData(data)
                        if ret==true then
                            if self.curPage<1 then 
                                self.curPage=rewardCenterVoApi:getMaxPage() 
                            end
                            if self.curPage>rewardCenterVoApi:getMaxPage() then 
                                self.curPage=1
                            end
                            self:refreshContent()
                        end
                    end
                    local temPage = self.curPage
                    if temPage<1 then 
                        temPage=rewardCenterVoApi:getMaxPage() 
                    end
                    if temPage>rewardCenterVoApi:getMaxPage() then 
                        temPage=1
                    end
                    socketHelper:getRewardCenterList(temPage,rewardCenterVoApi:getMaxNum(),sendMoreHandler)
                else
                    if rewardCenterVoApi:isHasReward()==true then
                        self:refreshContent()
                    else
                        self:close()
                    end
                    
                end
            end
        end
        if SizeOfTable(rewardCenterVoApi:getAllRewardId())>0 then
            socketHelper:getRewardCenterReward(rewardCenterVoApi:getAllRewardId(),getRewadCallback)
        else
            -- print("-------dmj----------没有可以领取的奖励")
        end
    end
    local function closeHandler( ... )
        rewardCenterVoApi:deleteAllExpireRewardItems()
        self:close()
    end
    local closeBtn=GetButtonItem6("ui2022_closeBtn.png",closeHandler)
    closeBtn:setAnchorPoint(ccp(0.5,0.5))
    closeBtn:setPosition(self.bgSize.width-27,self.bgSize.height-35)
    local closeBtnMenu=CCMenu:createWithItem(closeBtn)
    closeBtnMenu:setPosition(0,0)
    closeBtnMenu:setTouchPriority(-(self.layerNum-1)*20-9)
    dialogBg:addChild(closeBtnMenu,2)
    -- self.layerNum=self.layerNum+1

    local getAllRewardBtn=GetButtonItem6("newUI_btn6.png",getAllRewardHandler,getlocal("alien_tech_acceptAll"),G_getLS(20,16))
    getAllRewardBtn:setAnchorPoint(ccp(0.5,0.5))
    getAllRewardBtn:setPosition(self.bgSize.width/2,0)
    local getAllRewardMenu=CCMenu:createWithItem(getAllRewardBtn)
    getAllRewardMenu:setPosition(0,0)
    getAllRewardMenu:setTouchPriority(-(self.layerNum-1)*20-9)
    dialogBg:addChild(getAllRewardMenu,2)

    -- 奖励列表
    self.listNum = SizeOfTable(rewardCenterVoApi:getRewardVoList())
    local tvHight = dialogBg:getContentSize().height - 255 - 75
    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(dialogBg:getContentSize().width,tvHight),nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-5)
    self.tv:setAnchorPoint(ccp(0,1))
    self.tv:setPosition(0,75)
    dialogBg:addChild(self.tv,3)

    local topSp = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(9,9,2,2),function()end);
    topSp:setAnchorPoint(ccp(0.5,0))
    topSp:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
    dialogBg:addChild(topSp)
    topSp:setPosition(self.bgSize.width/2,self.tv:getPositionY()+tvHight)
    topSp:setTouchPriority(-(self.layerNum-1)*20-8)
    topSp:setVisible(false)

    local bottomSp = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(9,9,2,2),function()end);
    bottomSp:setAnchorPoint(ccp(0.5,1))
    bottomSp:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
    dialogBg:addChild(bottomSp)
    bottomSp:setPosition(self.bgSize.width/2,self.tv:getPositionY())
    bottomSp:setTouchPriority(-(self.layerNum-1)*20-8)
    bottomSp:setVisible(false)

    local blackBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(9,9,2,2),function()end);
    blackBg:setAnchorPoint(ccp(0.5,0.5))
    blackBg:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
    dialogBg:addChild(blackBg,-1)
    blackBg:setPosition(self.bgSize.width/2,self.bgSize.height/2)
    blackBg:setTouchPriority(-(self.layerNum-1)*20-1)

    return self.bgLayer
end


--这里是tableView的详细逻辑 handler:方法索引  fn:方法名 idx:cell索引 cel:cell
function rewardCenterDialog:eventHandler(handler,fn,idx,cel)
    local temHeight = 144
    -- local temLbHeight = 28
    if fn=="numberOfCellsInTableView" then
        return self.listNum
    elseif fn=="tableCellSizeForIndex" then
        local tmpSize
        -- local rewardVo=rewardCenterVoApi:getRewardVoByIndex(idx)
        -- if rewardVo then
        --     local temRewardDescLb=GetTTFLabelWrap(rewardVo:getRewardDescStr(),G_t5,CCSizeMake(self.bgLayer:getContentSize().width-20, 0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
        --     if temRewardDescLb:getContentSize().height>temLbHeight then--大于2行的，高度需要动态计算
        --         temHeight=temHeight-temLbHeight+temRewardDescLb:getContentSize().height
        --     end
        -- end
        tmpSize=CCSizeMake(self.bgSize.width,temHeight)
        return tmpSize
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()
            local rewardVo=rewardCenterVoApi:getRewardVoByIndex(idx)
            if rewardVo then
                -- local startY = 250-26
                -- 背景
                local function cellClick( ... )
                    -- body
                end
                -- local rewardDescLb=GetTTFLabelWrap(rewardVo:getRewardDescStr(),G_t5,CCSizeMake(self.bgLayer:getContentSize().width-36, 0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
                local sprieBg=LuaCCScale9Sprite:createWithSpriteFrameName("ui2022_rewardCenterCell.png",CCRect(110, 67, 1, 1),cellClick)
                -- if rewardDescLb:getContentSize().height>temLbHeight then--大于2行的，高度需要动态计算
                --     temHeight=temHeight-temLbHeight+rewardDescLb:getContentSize().height
                --     startY=temHeight-10
                -- end
                -- sprieBg:setContentSize(CCSizeMake(self.bgLayer:getContentSize().width-20,temHeight-10))
                sprieBg:setAnchorPoint(ccp(0.5,0.5))
                sprieBg:setPosition(self.bgSize.width/2,temHeight/2)
                sprieBg:setTouchPriority(-(self.layerNum-1)*20-2)
                cell:addChild(sprieBg)

                -- 小标题以及描述，日期
                local rewardTitleLb=GetTTFLabel(rewardVo:getRewardTitleStr(),G_getLS(20,16))
                rewardTitleLb:setAnchorPoint(ccp(0,0.5))
                rewardTitleLb:setPosition(15,sprieBg:getContentSize().height-18)
                sprieBg:addChild(rewardTitleLb,3)

                local expireTimeLb=GetTTFLabel(rewardVo:getExpireTimeStr(),20)
                expireTimeLb:setAnchorPoint(ccp(1,0.5))
                expireTimeLb:setPosition(sprieBg:getContentSize().width-rewardTitleLb:getPositionX(),rewardTitleLb:getPositionY())
                sprieBg:addChild(expireTimeLb,3)

                local rewardDescLb=GetTTFLabelWrap(rewardVo:getRewardDescStr(),G_getLS(18,15),CCSizeMake(400, 0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
                rewardDescLb:setAnchorPoint(ccp(0,0.5))
                rewardDescLb:setPosition(15,sprieBg:getContentSize().height-52)
                sprieBg:addChild(rewardDescLb,3)

                -- 奖励列表
                -- print("-----dmj----len:"..SizeOfTable(rewardVo.reward))
                -- G_dayin(rewardVo.reward)
                local curRewardList = FormatItem(rewardVo.reward)
                local rewardVd = self:initRewarListDialog(curRewardList,idx)
                rewardVd:setAnchorPoint(ccp(0,0))
                rewardVd:setPosition(rewardTitleLb:getPositionX(),5)
                -- rewardVd:setTag(idx)
                sprieBg:addChild(rewardVd,4)
                
                
                -- 领取按钮或者已过期文本
                local function getRewadHandler(tag,object)
                    if G_checkClickEnable()==false then
                        do
                            return
                        end
                    else
                        base.setWaitTime=G_getCurDeviceMillTime()
                    end
                    if self and self.tv and self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==true then
                        do return end
                    end
                    PlayEffect(audioCfg.mouseClick)
                    local function getRewadCallback(fn,data)
                        local ret,sData=base:checkServerData(data)
                        if ret==true then
                            if sData and sData.data and sData.data.accessory then
                                accessoryVoApi:onRefreshData(sData.data.accessory)
                            end
                            if sData and sData.data.success and SizeOfTable(sData.data.success)>0 then
                                if rewardVo and rewardVo.title=="ttjj" then
                                    G_dadian2("ac_ttjj",1)
                                end
                                local id = sData.data.success[1]
                                local award=rewardCenterVoApi:getRewardListById(id)
                                local reward = FormatItem(award)
                                local rewardStr=getlocal("daily_lotto_tip_10")
                                if reward then
                                    G_showRewardTip(reward,true)
                                    -- for k,v in pairs(reward) do
                                    --     if k==SizeOfTable(reward) then
                                    --         rewardStr = rewardStr .. v.name .. " x" .. v.num
                                    --     else
                                    --         rewardStr = rewardStr .. v.name .. " x" .. v.num .. ","
                                    --     end
                                    --     -- G_addPlayerAward(v.type, v.key, v.id,tonumber(v.num), nil, true)
                                    -- end
                                    -- smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),rewardStr ,30)
                                    rewardCenterVoApi:deleteRewardItemById(id)

                                    if rewardCenterVoApi:getIsMore()== true and rewardCenterVoApi:isHasReward()==false then
                                        local function sendMoreHandler(fn,data)
                                            local ret,sData=base:checkServerData(data)
                                            if ret==true then
                                                if self.curPage<1 then 
                                                    self.curPage=rewardCenterVoApi:getMaxPage() 
                                                end
                                                if self.curPage>rewardCenterVoApi:getMaxPage() then 
                                                    self.curPage=1
                                                end
                                                self:refreshContent()
                                            end
                                        end
                                        local temPage = self.curPage
                                        if temPage<1 then 
                                            temPage=rewardCenterVoApi:getMaxPage() 
                                        end
                                        if temPage>rewardCenterVoApi:getMaxPage() then 
                                            temPage=1
                                        end
                                        socketHelper:getRewardCenterList(temPage,rewardCenterVoApi:getMaxNum(),sendMoreHandler)
                                    else
                                        if rewardCenterVoApi:isHasReward()==true then
                                            self:refreshContent()
                                        else
                                            self:close()
                                        end
                                        
                                    end
                                end
                            elseif  sData and sData.data.fail and SizeOfTable(sData.data.fail)>0 then
                                 -- 该奖励物品已经过期
                                rewardCenterVoApi:deleteFailAllRewardItem(sData.data.fail)
                                if rewardCenterVoApi:isHasReward()==true then
                                    self:refreshContent(true)
                                else
                                    self:close()
                                end
                            end
                        end
                    end
                    socketHelper:getRewardCenterReward({rewardVo:getId()},getRewadCallback)
                end
                if rewardVo:isExpire()==true then
                    local expireLb=GetTTFLabelWrap(getlocal("expireDesc"),G_getLS(20,16),CCSizeMake(120, 0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
                    expireLb:setAnchorPoint(ccp(0.5,0))
                    expireLb:setPosition(sprieBg:getContentSize().width-65,40)
                    cell:addChild(expireLb,5)
                else
                    local getRewardBtn=GetButtonItem6("newUI_btn6.png",getRewadHandler,getlocal("daily_scene_get"),G_getLS(22,18))
                    getRewardBtn:setAnchorPoint(ccp(0.5,0.5))
                    getRewardBtn:setScale(0.7)
                    getRewardBtn:setPosition(sprieBg:getContentSize().width-65,40)
                    local getRewardBtnMenu=CCMenu:createWithItem(getRewardBtn)
                    getRewardBtnMenu:setPosition(0,0)
                    getRewardBtnMenu:setTouchPriority(-(self.layerNum-1)*20-4)
                    cell:addChild(getRewardBtnMenu,5)
                    getRewardBtnMenu:setTag(idx+1)
                end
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

function rewardCenterDialog:initRewarListDialog(curRewardList,index)
    local rewardBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(9, 9, 2, 2),function()end)
    rewardBg:setContentSize(CCSizeMake(400,65))
    rewardBg:setPosition(ccp(0,0))
    rewardBg:setAnchorPoint(ccp(0,0))
    rewardBg:setOpacity(0)

    local cellWidth, cellHeight = 65, 65
    local tv
    local function callBack2(handler,fn,idx,cell)
        if fn=="numberOfCellsInTableView" then
            return SizeOfTable(curRewardList)
        elseif fn=="tableCellSizeForIndex" then
            local tmpSize=CCSizeMake(65,65)
            return tmpSize
        elseif fn=="tableCellAtIndex" then
            local cell=CCTableViewCell:new()
            cell:autorelease()
            local rewardItem = curRewardList[idx+1]
            if rewardItem then 
                local function showTip()
                    if G_checkClickEnable()==false then
                        do
                            return
                        end
                    else
                        base.setWaitTime=G_getCurDeviceMillTime()
                    end
                    if tv and tv:getScrollEnable()==true and tv:getIsScrolled()==true then
                        return
                    end
                    if rewardItem then
                        propInfoDialog:create(sceneGame,rewardItem,self.layerNum+1)
                    end
                end
                local iconSize=60
                local iconSp = G_getItemIcon(rewardItem,nil,true,self.layerNum,showTip)
                iconSp:setAnchorPoint(ccp(0.5,0.5))
                iconSp:setPosition(cellWidth/2,cellHeight/2)
                iconSp:setTouchPriority(-(self.layerNum-1)*20-3)
                cell:addChild(iconSp)
                iconSp:setScale(iconSize/iconSp:getContentSize().width)

                local numLb=GetTTFLabel("x"..rewardItem.num,18)
                numLb:setAnchorPoint(ccp(1,0))
                numLb:setPosition(iconSp:getPositionX()+iconSize/2-2,3)
                cell:addChild(numLb,3)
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
    local hd2= LuaEventHandler:createHandler(callBack2)
    tv=LuaCCTableView:createHorizontalWithEventHandler(hd2,CCSizeMake(rewardBg:getContentSize().width,rewardBg:getContentSize().height),nil)
    tv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
    tv:setAnchorPoint(ccp(0,0))
    tv:setPosition(ccp(0,0))
    rewardBg:addChild(tv,self.layerNum)

    return rewardBg
end

function rewardCenterDialog:eventHandler2(handler,fn,idx,cel,curRewardList,index)
    
    
end

-- 翻页按钮
function rewardCenterDialog:initPageBtn()
    
    local scale=1.3
    if self.leftBtn==nil then
        local function leftPageHandler()
            if G_checkClickEnable()==false then
                do
                    return
                end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end

            if self.isAnimation==true or (battleScene and battleScene.isBattleing==true) then
                do return end
            end

            PlayEffect(audioCfg.mouseClick)

            self:leftPage()

        end
        self.leftBtn=GetButtonItem6("ui2022_rwdCenterArrow.png",leftPageHandler)
        self.leftBtn:setPosition(-15,self.bgLayer:getContentSize().height/2)
        local leftMenu=CCMenu:createWithItem(self.leftBtn)
        leftMenu:setTouchPriority(-(self.layerNum-1)*20-9)
        self.bgLayer:addChild(leftMenu,6)
        leftMenu:setPosition(0,0)

        local posX,posY=self.leftBtn:getPosition()
        local posX2=posX+20

        local mvTo=CCMoveTo:create(0.5,ccp(posX,posY))
        local fadeIn=CCFadeIn:create(0.5)
        local carray=CCArray:create()
        carray:addObject(mvTo)
        carray:addObject(fadeIn)
        local spawn=CCSpawn:create(carray)

        local mvTo2=CCMoveTo:create(0.5,ccp(posX2,posY))
        local fadeOut=CCFadeOut:create(0.5)
        local carray2=CCArray:create()
        carray2:addObject(mvTo2)
        carray2:addObject(fadeOut)
        local spawn2=CCSpawn:create(carray2)

        local seq=CCSequence:createWithTwoActions(spawn2,spawn)
        self.leftBtn:runAction(CCRepeatForever:create(seq))
    end

    if self.rightBtn==nil then
        local function rightPageHandler()
            if G_checkClickEnable()==false then
                do
                    return
                end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end

            if self.isAnimation==true or (battleScene and battleScene.isBattleing==true) then
                do return end
            end

            PlayEffect(audioCfg.mouseClick)
            
            self:rightPage()

        end
        self.rightBtn=GetButtonItem("leftBtnGreen.png","leftBtnGreen.png","leftBtnGreen.png",rightPageHandler,11,nil,nil)
        self.rightBtn:setRotation(180)
        self.rightBtn:setPosition(self.bgLayer:getContentSize().width+15,self.bgLayer:getContentSize().height/2)
        local rightMenu=CCMenu:createWithItem(self.rightBtn)
        rightMenu:setPosition(0,0)
        rightMenu:setTouchPriority(-(self.layerNum-1)*20-9)
        self.bgLayer:addChild(rightMenu,6)

        local posX,posY=self.rightBtn:getPosition()
        local posX2=posX-20

        local mvTo=CCMoveTo:create(0.5,ccp(posX,posY))
        local fadeIn=CCFadeIn:create(0.5)
        local carray=CCArray:create()
        carray:addObject(mvTo)
        carray:addObject(fadeIn)
        local spawn=CCSpawn:create(carray)

        local mvTo2=CCMoveTo:create(0.5,ccp(posX2,posY))
        local fadeOut=CCFadeOut:create(0.5)
        local carray2=CCArray:create()
        carray2:addObject(mvTo2)
        carray2:addObject(fadeOut)
        local spawn2=CCSpawn:create(carray2)

        local seq=CCSequence:createWithTwoActions(spawn2,spawn)
        self.rightBtn:runAction(CCRepeatForever:create(seq))
    end

    local pageStr = self.curPage.."/"..rewardCenterVoApi:getMaxPage()
    self.pageLb=GetTTFLabel(pageStr,G_t5)
    self.pageLb:setPosition(self.bgLayer:getContentSize().width/2,45)
    self.bgLayer:addChild(self.pageLb,6)

    self:controlPageBtn()
end

function rewardCenterDialog:refreshContent(needRecord)
    if G_checkCanRrefreshAfterRequest(self) == true then
        self.listNum = SizeOfTable(rewardCenterVoApi:getRewardVoList())
        local recordPoint = self.tv:getRecordPoint()
        self.tv:reloadData()
        if needRecord then
            self.tv:recoverToRecordPoint(recordPoint)
        end
        self:refresh()
        self:controlPageBtn()
    end
end

function rewardCenterDialog:leftPage()
    local function sendMoreHandler(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            self.curPage=self.curPage-1
            if self.curPage<1 then 
                self.curPage=rewardCenterVoApi:getMaxPage() 
            end
            if self.curPage>rewardCenterVoApi:getMaxPage() then 
                self.curPage=1
            end
            self:refreshContent()
        end
    end
    local temPage = self.curPage-1
    if temPage<1 then 
        temPage=rewardCenterVoApi:getMaxPage() 
    end
    if temPage>rewardCenterVoApi:getMaxPage() then 
        temPage=1
    end
    socketHelper:getRewardCenterList(temPage,rewardCenterVoApi:getMaxNum(),sendMoreHandler)

end

function rewardCenterDialog:rightPage()
    local function sendMoreHandler(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            self.curPage=self.curPage+1
            if self.curPage<1 then 
                self.curPage=rewardCenterVoApi:getMaxPage() 
            end
            if self.curPage>rewardCenterVoApi:getMaxPage() then 
                self.curPage=1
            end
            self:refreshContent()
        end
    end
    local temPage = self.curPage+1
    if temPage<1 then 
        temPage=rewardCenterVoApi:getMaxPage() 
    end
    if temPage>rewardCenterVoApi:getMaxPage() then 
        temPage=1
    end
    socketHelper:getRewardCenterList(temPage,rewardCenterVoApi:getMaxNum(),sendMoreHandler)
    
end

function rewardCenterDialog:controlPageBtn()
    local maxPage = rewardCenterVoApi:getMaxPage()
    if maxPage>1 then
        if self.leftBtn then
            self.leftBtn:setVisible(true)
        end    
        if self.rightBtn then
            self.rightBtn:setVisible(true)
        end
    else
        if self.leftBtn then
            self.leftBtn:setVisible(false)
        end
        if self.rightBtn then
            self.rightBtn:setVisible(false)
        end
    end
    if self.pageLb then
        local pageStr = self.curPage.."/"..rewardCenterVoApi:getMaxPage()
        self.pageLb:setString(pageStr)
    end
end


--刷新板子
function rewardCenterDialog:refresh()
    if self.rewardNumLb and rewardCenterVoApi then
        self.rewardNumLb:setString("x"..tostring(rewardCenterVoApi:getTotalRewarNum()))
    end
end

function rewardCenterDialog:tick()

end

function rewardCenterDialog:close()
    self:dispose()
end

function rewardCenterDialog:dispose()
    self.pageLb=nil
    self.curPage=1
    self.rewardNumLb=nil
    self.listNum=0
    self.layerNum=0
    self.maxNum=1
    if self and self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end

    G_rp("boatImage/mainUi/activity/speedupDiscImage")
    G_rp("public/rewardCenter/rewardCenterImage")
    
    CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("public/allianceWar2/allianceWar2.plist")
    CCTextureCache:sharedTextureCache():removeTextureForKey("public/allianceWar2/allianceWar2.pvr.ccz")
end
