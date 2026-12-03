--添砖加瓦维修阶段奖励小面板
acWyhdRewardSDialog=smallDialog:new()
function acWyhdRewardSDialog:new(callback)
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    self.callback=callback
    return nc
end

function acWyhdRewardSDialog:init(layerNum)
    local vo = acWyhdVoApi:getAcVo()

    self.isTouch=nil
    self.layerNum=layerNum
    self.bgSize=CCSizeMake(600,700)
    self.dialogLayer=CCLayer:create()

    local function nilFun()
    end
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRect(0,0,10,10),nilFun)
    touchDialogBg:setTouchPriority(-(self.layerNum-1)*20-1)
    touchDialogBg:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
    touchDialogBg:setOpacity(0)
    touchDialogBg:setPosition(G_VisibleSizeWidth/2,G_VisibleSizeHeight/2)
    self.dialogLayer:addChild(touchDialogBg,1)
    
    local function close()
        PlayEffect(audioCfg.mouseClick)
        self:close()
    end

    local titleStr = getlocal("ac_wyhd_lb6")
    if vo and vo.version == 2 then
        titleStr = getlocal("ac_wyhd_lb6_v2")
    elseif vo and vo.version == 3 then
        titleStr = getlocal("ac_wyhd_lb6_v3")
    end

    self.bgLayer = G_getNewDialogBg(self.bgSize,titleStr,G_getLS(24,20),nil,self.layerNum,true,close)
    self.bgLayer:setPosition(G_VisibleSizeWidth/2,G_VisibleSizeHeight/2)
    self.bgLayer:setTouchPriority(-(self.layerNum-1)*20-2)
    self.dialogLayer:addChild(self.bgLayer,2)
    self.dialogLayer:setTouchPriority(-(self.layerNum-1)*20-1)

    local contentBg = LuaCCScale9Sprite:createWithSpriteFrameName("new_content_black.png",CCRect(1,1,2,2),function ()end)
    contentBg:setContentSize(CCSizeMake(G_SW+100,G_SH))
    contentBg:setAnchorPoint(ccp(0,0))
    contentBg:setPosition(ccp(-50, 0))
    contentBg:setOpacity(180)
    self.dialogLayer:addChild(contentBg,1)

    local tvBg = LuaCCScale9Sprite:createWithSpriteFrameName("new_content_black.png",CCRect(9,9,2,2),function ()end)
    tvBg:setContentSize(CCSizeMake(self.bgSize.width-4,self.bgSize.height - 50 - 100))
    tvBg:setAnchorPoint(ccp(0.5,0))
    tvBg:setOpacity(0)
    tvBg:setPosition(ccp(self.bgSize.width*0.5, 90))
    self.bgLayer:addChild(tvBg)

    local listCfg = vo.acCfg.lvRewardList
    local cellH = 140
    local getItem
    local tv
    local function updateShow()
        if tv then
            --tv:reloadData()
        end
        if getItem then
            if acWyhdVoApi:checkIFGetAllLvRe() == 1 then
                getItem:setEnabled(false)
            else
                getItem:setEnabled(true)
            end
        end 
    end
    local function tvCallBack(handler,fn,idx,cel)
        if fn=="numberOfCellsInTableView" then
            if listCfg then
                return SizeOfTable(listCfg)
            end
            return 0
        elseif fn=="tableCellSizeForIndex" then
            return  CCSizeMake(self.bgSize.width,cellH)
        elseif fn=="tableCellAtIndex" then
            local cell=CCTableViewCell:new()
            cell:autorelease()
            
            local lv = idx+1--阶段
            local cellBg=LuaCCScale9Sprite:createWithSpriteFrameName("common_cellBkg.png", CCRect(12, 12, 96, 96),function ( ... ) end)
            cellBg:setAnchorPoint(ccp(0.5,1))
            cellBg:setContentSize(CCSizeMake(self.bgSize.width-20,cellH-5))
            cellBg:setPosition(ccp(self.bgSize.width *0.5,cellH))
            cell:addChild(cellBg)

            local titleBg = CCSprite:createWithSpriteFrameName("common_rank5.png")
            titleBg:setAnchorPoint(ccp(0,1))
            titleBg:setPosition(ccp(0,cellBg:getContentSize().height))
            cellBg:addChild(titleBg)

            local titleLbStr = getlocal("ac_tzjw_reward",{lv})

            local titleLb=GetTTFLabelWrap(titleLbStr,G_t5,CCSizeMake(cellBg:getContentSize().width-20,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
            titleLb:setAnchorPoint(ccp(0,0.5))
            titleLb:setPosition(ccp(10,titleBg:getContentSize().height*0.5))
            titleBg:addChild(titleLb)

            -- lv = lv + 1--该阶段完成的奖励配置在下一级中配置
            local function checkTvScroll()
                if tv and tv:getScrollEnable()==true and tv:getIsScrolled()==false then
                    return true
                else
                    return false
                end
            end
            local award = FormatItem(listCfg[lv].reward,nil,true)
            local iconX,iconY = 50,50
            for k,v in pairs(award) do
              local icon,iconScale=G_getItemIcon(v,80,true,self.layerNum,checkTvScroll,nil,nil,nil,nil,true)
              icon:setTouchPriority(-(self.layerNum-1)*20-3)
              icon:setAnchorPoint(ccp(0.5,0.5))
              icon:setPosition(iconX,iconY)
              cellBg:addChild(icon)
              iconX = iconX + 90
            end

            
            local state = acWyhdVoApi:getLvReStateByLv(lv) 
            local str,lbColor
            if state == 2 then
                str = getlocal("activity_hadReward")
            elseif state == 1 then
                str = getlocal("canReward")
                lbColor = G_ownedColor
            else
                str = getlocal("noReached")
            end

            local stateLb=GetTTFLabelWrap(str,20,CCSizeMake(200,0),kCCTextAlignmentRight,kCCVerticalTextAlignmentCenter)
            stateLb:setAnchorPoint(ccp(1,0.5))
            stateLb:setPosition(ccp(cellBg:getContentSize().width-20,iconY))
            cellBg:addChild(stateLb)
            if lbColor then
                stateLb:setColor(lbColor)
            end

            return cell
        elseif fn=="ccTouchBegan" then
            isMoved=false
            return true
        elseif fn=="ccTouchMoved" then
            isMoved=true
        elseif fn=="ccTouchEnded"  then

        end
    end
    local hd= LuaEventHandler:createHandler(tvCallBack)
    tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(tvBg:getContentSize().width,tvBg:getContentSize().height-10),nil)
    tv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
    tv:setPosition(ccp(0,5))
    tvBg:addChild(tv)
    tv:setMaxDisToBottomOrTop(80)

    local topForbidSp = LuaCCScale9Sprite:createWithSpriteFrameName("new_content_black.png",CCRect(9,9,2,2), nilFun)
    topForbidSp:setContentSize(CCSizeMake(tvBg:getContentSize().width,(G_VisibleSizeHeight - self.bgSize.height)*0.5+self.bgSize.height - tvBg:getPositionY() - tvBg:getContentSize().height))
    topForbidSp:setTouchPriority(-(self.layerNum - 1) * 20 - 5)
    topForbidSp:setAnchorPoint(ccp(0.5, 0))
    topForbidSp:setPosition(tvBg:getPositionX(),tvBg:getPositionY()+tvBg:getContentSize().height)
    topForbidSp:setVisible(false)
    self.bgLayer:addChild(topForbidSp)

    local bottomForbidSp = LuaCCScale9Sprite:createWithSpriteFrameName("new_content_black.png",CCRect(9,9,2,2), nilFun)
    bottomForbidSp:setContentSize(CCSizeMake(tvBg:getContentSize().width,(G_VisibleSizeHeight - self.bgSize.height)*0.5+tvBg:getPositionY()))
    bottomForbidSp:setTouchPriority(-(self.layerNum - 1) * 20 - 5)
    bottomForbidSp:setAnchorPoint(ccp(0.5, 1))
    bottomForbidSp:setPosition(tvBg:getPositionX(),tvBg:getPositionY())
    bottomForbidSp:setVisible(false)
    self.bgLayer:addChild(bottomForbidSp)

    local function getAllRewardBack()
        if self.callback then
            self.callback()
        end
        if tv then
            --tv:reloadData()
        end
    end
    local function getAllReward()
        if vo.exp > 0 then
            acWyhdVoApi:getAllLvReward(getAllRewardBack)
            if getItem then
                getItem:setEnabled(false)
                self:close()
            end
        else
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("backstage30810"),30)
        end
    end
    getItem = GetButtonItem("common_by_btn.png","common_by_btnDown.png","common_by_btnDown.png",getAllReward,nil,getlocal("activity_fqdzz_one_key_reward"),25)
    getItem:setAnchorPoint(ccp(0.5,0.5))
    local btnEnable = true
    if vo.joinFlag == 0 then
        btnEnable = false
    end
    local getBtn = CCMenu:createWithItem(getItem)
    getBtn:setPosition(ccp(self.bgSize.width*0.5,45))
    getBtn:setTouchPriority(-(self.layerNum-1)*20-6)
    self.bgLayer:addChild(getBtn)
    if acWyhdVoApi:checkIFGetAllLvRe() == 1 then
        getItem:setEnabled(false)
    else
        getItem:setEnabled(true)
        getItem:setEnabled(btnEnable)
    end

    self:show()

    sceneGame:addChild(self.dialogLayer,self.layerNum)
    return self.dialogLaye
end

function acWyhdRewardSDialog:dispose()
    self = nil
end