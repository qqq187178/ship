--添砖加瓦之页签4，维修商店
acTzjwTab4 = commonDialog:new()
function acTzjwTab4:new(parentDialog)
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    self.parentDialog = parentDialog
    self.propItem1 = nil
    self.propItem2 = nil
    self.pNumTb = nil
    spriteController:addPlist("public/acpfzm.plist")
    spriteController:addTexture("public/acpfzm.png")
    return nc
end

function acTzjwTab4:initTableView()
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
    local topSpStr = "ac_tzjw_bar_top4.jpg"
    local exitBtnStr1 = "acAnniversary3_exit1.png"
    local exitBtnStr2 = "acAnniversary3_exit2.png"
    local btnPicStr = "new_info_btn.png"
    local btnPicDownStr = "new_info_btn_down.png"
    local infoScale = 0.8
    local infoStr = "ac_tzjw_sub4_info"
    local bigBgRect = CCRect(303, 65, 2, 136)
    if version > 1 then
        bigBgStr = "acAnniversary3_big_bg_v"..version..".png"
        bgSpStr = "public/tzjw/ac_tzjw_bigBg1_v"..version..".jpg"
        topSpStr = "ac_tzjw_bar_top4_v"..version..".jpg"
        exitBtnStr1 = "acAnniversary3_exit1_v"..version..".png"
        exitBtnStr2 = "acAnniversary3_exit2_v"..version..".png"
        btnPicStr="ai_info.png"
        btnPicDownStr="ai_info_down.png"
        infoScale = 1.5
        infoStr = "ac_tzjw_sub4_info_v"..version.."_"
    end
    if version == 3 or version == 4 then
        infoScale = 1
        bgSpStr = "public/tzjw/ac_tzjw_bigBg1_v3.jpg"
        bigBgStr = "acAnniversary3_big_bg_v3.png"
        btnPicStr = "new_info_btn.png"
        btnPicDownStr = "new_info_btn_down.png"
        exitBtnStr1 = "acAnniversary3_exit1_v3.png"
        exitBtnStr2 = "acAnniversary3_exit1_v3.png"
        topSpStr = "ac_tzjw_bar_top4_v3.jpg"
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

    local topSp = LuaCCSprite:createWithSpriteFrameName(topSpStr,function () end)
    topSp:setTouchPriority(-(self.layerNum-1)*20-3)
    topSp:setAnchorPoint(ccp(0.5,1))
    topSp:setPosition(G_VisibleSizeWidth*0.5,self.bigBg:getPositionY()-64)
    self.bgLayer:addChild(topSp)

    if version>1 then
        local vo=acTzjwVoApi:getAcVo()
        local cfg=vo.acCfg
        if cfg.report then
            local function logFun(tag,object)
                local report=G_Json.decode(cfg.report)
                local data={data={report=report},isAttacker=true,isReport=true}
                battleScene:initData(data)
            end

            local playItem = GetButtonItem("acwnxp_play.png", "acwnxp_playDown.png", "acwnxp_playDown.png", logFun)
            playItem:setAnchorPoint(ccp(0,0))
            local playBtn = CCMenu:createWithItem(playItem)
            playBtn:setPosition(3,3)
            playBtn:setTouchPriority(-(self.layerNum-1)*20-4)
            topSp:addChild(playBtn)
        end
    end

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

    self.propItem1,self.propItem2 = acTzjwVoApi:getPropCfg()

    self.pNumTb=acTzjwVoApi:getPropNumTb()
    
    local tvH = topSp:getPositionY() - topSp:getContentSize().height
    local costIconSize = 40
    local costIcon1 = CCSprite:createWithSpriteFrameName(self.propItem1.pic)
    costIcon1:setScale(costIconSize/math.max(costIcon1:getContentSize().width,costIcon1:getContentSize().height))
    costIcon1:setAnchorPoint(ccp(0,0.5))
    costIcon1:setPosition(ccp(topSp:getPositionX() +  topSp:getContentSize().width * 0.5 - 120 - costIconSize*2 ,tvH + 17))
    self.bgLayer:addChild(costIcon1,2)

    local costIcon2 = CCSprite:createWithSpriteFrameName(self.propItem2.pic)
    costIcon2:setScale(costIconSize/math.max(costIcon2:getContentSize().width,costIcon2:getContentSize().height))
    costIcon2:setAnchorPoint(ccp(0,0.5))
    costIcon2:setPosition(ccp(topSp:getPositionX() +  topSp:getContentSize().width * 0.5 - 60 - costIconSize,tvH + 17))
    self.bgLayer:addChild(costIcon2,2)

    local hadNumLb1 = GetTTFLabel(FormatNumber(self.pNumTb[1]),fontSize)
    hadNumLb1:setAnchorPoint(ccp(0,0.5))
    hadNumLb1:setPosition(ccp(costIcon1:getPositionX()+costIconSize - 5,costIcon1:getPositionY()))
    self.bgLayer:addChild(hadNumLb1,2)
    hadNumLb1:setTag(10)

    local hadNumLb2 = GetTTFLabel(FormatNumber(self.pNumTb[2]),fontSize)
    hadNumLb2:setAnchorPoint(ccp(0,0.5))
    hadNumLb2:setPosition(ccp(costIcon2:getPositionX()+costIconSize - 5,costIcon2:getPositionY()))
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

function acTzjwTab4:eventHandler(handler, fn, idx, cel)
    if fn == "numberOfCellsInTableView" then
        return acTzjwVoApi:getExchangeListSize()
    elseif fn == "tableCellSizeForIndex" then
        local cellHeight = 185
        if self.version>1 and self.version == 2 then
            cellHeight = 150
        end
        return CCSizeMake(G_VisibleSizeWidth, cellHeight)
    elseif fn == "tableCellAtIndex" then
        local cell = CCTableViewCell:new()
        cell:autorelease()
        
        local exchangeIndex = idx+1
        local info=acTzjwVoApi:getExchangeItemCfg(exchangeIndex)
        if info then
            local maxNum = info.limit--最大兑换数量
            local rewardTb = FormatItem(info.reward,nil,true)--奖励配置
            local getNum = acTzjwVoApi:getExchangedNum(exchangeIndex)--已兑换数量

            local cellW,cellH=G_VisibleSizeWidth-60,180
            local backSprie
            local titleColor = G_ColorBlue
            local fontColor = G_ColorWhite
            local exchangeItemStr1 = "common_cb_btn.png"
            local exchangeItemStr2 = "common_cb_btnDown.png"
            local bkgxxStr = "ac_pfzm_0.png"
            local sspScale = 1.2
            local slbColor = G_ColorWhite
            local checkBgStr = "ac_pfzm_4.png"
            local checkedStr = "ac_pfzm_3.png"
            if self.version>1 and self.version==2 then
                backSprie = CCSprite:createWithSpriteFrameName("ac_tzjw_cellBg1.png")
                titleColor = ccc3(26,55,34)
                fontColor = ccc3(26,55,34)
                exchangeItemStr1 = "newYear_btn_yellow.png"
                exchangeItemStr2 = "newYear_btnDown_yellow.png"
                -- cellW=G_VisibleSizeWidth-80
                cellH=150
                bkgxxStr = "ac_tzjw_codeBg.png"
                sspScale = 1
                slbColor = ccc3(142,222,193)
            elseif self.version == 3 then
                exchangeItemStr1 = "ac_common_btn15.png"
                exchangeItemStr2 = "ac_common_btn16.png"
                checkBgStr = "ac_tzjw_checkBg.png"
                checkedStr = "ac_tzjw_checked.png"
                titleColor = G_ColorWhite
                cellH=175
                backSprie = LuaCCScale9Sprite:createWithSpriteFrameName("ac_tzjw_cellBg5.png", CCRect(58, 95, 1, 1), function () end)
                backSprie:setContentSize(CCSizeMake(cellW, cellH))
                slbColor = ccc3(150,135,75)
            else
                backSprie = LuaCCScale9Sprite:createWithSpriteFrameName("common_cellBkg.png", CCRect(12, 12, 96, 96), function () end)
                backSprie:setContentSize(CCSizeMake(cellW, cellH))
            end

            -- local backSprie = LuaCCScale9Sprite:createWithSpriteFrameName("common_cellBkg.png", CCRect(12, 12, 96, 96), function () end)
            -- backSprie:setContentSize(CCSizeMake(cellW, cellH))
            backSprie:setAnchorPoint(ccp(0.5, 0))
            backSprie:setPosition(G_VisibleSizeWidth*0.5,5)
            cell:addChild(backSprie)
            
            local fontSize = G_getLS(20,18)
            
            if rewardTb then
                local function checkTvScroll()
                    if self.tv:getScrollEnable() == true and self.tv:getIsScrolled() == false then
                        return true
                    else
                        return false
                    end
                end
                local icon,iconScale=G_getItemIcon(rewardTb[1],80,true,self.layerNum,checkTvScroll,nil,nil,nil,nil,true)
                icon:setTouchPriority(-(self.layerNum-1)*20-2)
                icon:setAnchorPoint(ccp(0.5,0.5))
                icon:setPosition(60,90)
                if self.version>1 and self.version == 2 then
                    icon:setPosition(70,70)
                end
                backSprie:addChild(icon)
            end

            local limitLb = GetTTFLabelWrap(getlocal("activity_jnbsd_list_desc",{math.max(maxNum-getNum,0),maxNum}), fontSize, CCSizeMake(cellW-40, 0), kCCTextAlignmentLeft, kCCVerticalTextAlignmentTop)
            limitLb:setAnchorPoint(ccp(0,1))
            limitLb:setPosition(20, cellH-10)
            backSprie:addChild(limitLb, 2)
            limitLb:setColor(titleColor)
            if self.version>1 and self.version == 2 then
                limitLb:setPosition(20, cellH-18)
            end
            
            -- 标题背景
            if self.version == 3 then
                G_addSp(backSprie, ccp(10,cellH - 5), "ac_tzjw_titleBg.png", {anchorCcp=ccp(0, 1), childNum = 1})
            end

            local function exchangeFun(exchangeTag,object)
                if self.tv:getScrollEnable() == true and self.tv:getIsScrolled() == false then
                    if G_checkClickEnable() == false then
                        do
                            return
                        end
                    else
                        base.setWaitTime = G_getCurDeviceMillTime()
                    end
                    PlayEffect(audioCfg.mouseClick)
                    self:gotoExchange(exchangeTag)
                end
            end
            local exchangeItem=GetButtonItem(exchangeItemStr1,exchangeItemStr2,exchangeItemStr2,exchangeFun,exchangeIndex,getlocal("code_gift"),G_getLS(20,14))
            exchangeItem:setAnchorPoint(ccp(0.5,0.5))
            local exchangeMenu=CCMenu:createWithItem(exchangeItem)
            exchangeMenu:setTouchPriority(-(self.layerNum-1)*20-2)
            backSprie:addChild(exchangeMenu)

            if getNum >= maxNum then
                exchangeItem:setEnabled(false)
            end

            local costIconSize = 40
            if info.num1 > 0 and info.num2 > 0 then
                exchangeMenu:setPosition(cellW-100,cellH*0.5 - costIconSize)
            else
                exchangeMenu:setPosition(cellW-100,cellH*0.5 - costIconSize * 0.5)
            end
            if self.version == 3 then
                exchangeMenu:setPosition(cellW-100,exchangeMenu:getPositionY() + 20)
                -- exchangeMenu:setPositionY(exchangeMenu:getPositionY() + 20)
            end
            local costY = exchangeMenu:getPositionY()+exchangeItem:getContentSize().height*0.5+costIconSize*0.5
            if info.num1 > 0 then
                local costIcon = CCSprite:createWithSpriteFrameName(self.propItem1.pic)
                if costIcon then
                    costIcon:setScale(costIconSize/math.max(costIcon:getContentSize().width,costIcon:getContentSize().height))
                    costIcon:setAnchorPoint(ccp(0.5,0.5))
                    costIcon:setPosition(ccp(exchangeMenu:getPositionX()-costIconSize*0.5,costY))
                    backSprie:addChild(costIcon) 
                end
                local costNumLb = GetTTFLabel(tostring(info.num1),fontSize)
                costNumLb:setAnchorPoint(ccp(0,0.5))
                costNumLb:setPosition(ccp(costIcon:getPositionX()+costIconSize*0.5,costIcon:getPositionY()))
                backSprie:addChild(costNumLb)
                costNumLb:setColor(fontColor)

                costY = costY + costIconSize

                if self.pNumTb[1] and self.pNumTb[1]<info.num1 then
                    costNumLb:setColor(G_ColorRed)
                    exchangeItem:setEnabled(false)
                end
            end

            if info.num2 > 0 then
                local costIcon = CCSprite:createWithSpriteFrameName(self.propItem2.pic)
                if costIcon then
                    costIcon:setScale(costIconSize/math.max(costIcon:getContentSize().width,costIcon:getContentSize().height))
                    costIcon:setAnchorPoint(ccp(0.5,0.5))
                    costIcon:setPosition(ccp(exchangeMenu:getPositionX()-costIconSize*0.5,costY))
                    backSprie:addChild(costIcon) 
                end
                local costNumLb = GetTTFLabel(tostring(info.num2),fontSize)
                costNumLb:setAnchorPoint(ccp(0,0.5))
                costNumLb:setPosition(ccp(costIcon:getPositionX()+costIconSize*0.5,costIcon:getPositionY()))
                backSprie:addChild(costNumLb)
                costNumLb:setColor(fontColor)

                if self.pNumTb[2] and self.pNumTb[2]<info.num2 then
                    costNumLb:setColor(G_ColorRed)
                    exchangeItem:setEnabled(false)
                end
            end

            local bkgxx = CCSprite:createWithSpriteFrameName(bkgxxStr)
            bkgxx:setAnchorPoint(ccp(0,0))
            bkgxx:setPosition(0,5)
            backSprie:addChild(bkgxx)

            local function touchGaojisp(hd,fn,checkTag)
                if self.tv:getScrollEnable() == true and self.tv:getIsScrolled() == false then
                    if G_checkClickEnable() == false then
                        do
                            return
                        end
                    else
                        base.setWaitTime = G_getCurDeviceMillTime()
                    end
                    PlayEffect(audioCfg.mouseClick)
                    if checkTag > 100 then
                        checkTag = checkTag - 100
                        local cfg = acTzjwVoApi:getExchangeItemCfg(checkTag)
                        if cfg then
                            local flag = acTzjwVoApi:getCheckTb(info.index)
                            local newFlag=0--是否屏蔽
                            if flag and flag==1 then--已屏蔽
                                newFlag=0
                            else
                                newFlag=1
                            end   
                            acTzjwVoApi:setCheckTb(info.index,newFlag) 
                            self:updateUI()
                        end
                    end
                end
            end

            local ssp1 = CCSprite:createWithSpriteFrameName(checkBgStr)
            ssp1:setAnchorPoint(ccp(0,0))
            ssp1:setPosition(5,5)
            ssp1:setScale(sspScale)
            backSprie:addChild(ssp1)

            local ssp2 = LuaCCSprite:createWithSpriteFrameName(checkedStr,touchGaojisp)
            ssp2:setAnchorPoint(ccp(0,0))
            ssp2:setPosition(5,5)
            ssp2:setTag(100+exchangeIndex)
            ssp2:setScale(sspScale)
            ssp2:setTouchPriority(-(self.layerNum-1)*20-2)
            backSprie:addChild(ssp2)

            local flag= acTzjwVoApi:getCheckTb(info.index)
            if flag and flag==1 then
                ssp2:setVisible(false)
            else
                ssp2:setVisible(true)
            end

            local slb=GetTTFLabel(getlocal("ac_pfzm_lb5"),G_getLS(22,18))
            slb:setAnchorPoint(ccp(0,0))
            slb:setPosition(40,6)
            backSprie:addChild(slb)
            slb:setColor(slbColor)

            if self.version>1 and self.version == 2 then
                bkgxx:setPosition(0,0)
                ssp1:setPosition(5,0)
                ssp2:setPosition(5,0)
                slb:setPosition(40,1)
            elseif self.version == 3 then
                bkgxx:setVisible(false)
                ssp1:setAnchorPoint(ccp(0.5, 0.5))
                ssp2:setAnchorPoint(ccp(0.5, 0.5))
                slb:setAnchorPoint(ccp(0, 0.5))
                ssp1:setPosition(23,23)
                ssp2:setPosition(23,23)
                slb:setPosition(46,23)

                -- 一条线
                G_addSp(backSprie, ccp(G_getW(backSprie)/2, slb:getPositionY() + G_getH(slb)/2 + 5), "ac_tzjw_line.png", {anchorCcp=ccp(0.5, 0), scaleX=(G_getW(backSprie) - 20)/36})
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

function acTzjwTab4:gotoExchange(exchangeTag)
    -- print("~~~~~~~~~exchangeTag: ", exchangeTag)
    local cfg = acTzjwVoApi:getExchangeItemCfg(exchangeTag)
    if cfg then
        local getNum = acTzjwVoApi:getExchangedNum(exchangeTag)--已兑换数量
        if getNum < cfg.limit then
            local tipStr = getlocal("ac_tzjw_sub4_tip")
            if self.version>1 then
                tipStr = getlocal("ac_tzjw_sub4_tip_v"..self.version)
            end

            local pNumTb = acTzjwVoApi:getPropNumTb()
            if (cfg.num1 > 0 and pNumTb[1] < cfg.num1) or (cfg.num2 > 0 and pNumTb[2] < cfg.num2) then
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tipStr,30)
                do return end
            end
            local maxBuyNum = math.min(99,cfg.limit - getNum)
            local reward = FormatItem(cfg.reward,nil,true)
            local buyItem
            for k,v in pairs(reward) do
                if v then
                    buyItem = v
                end
            end
            local function sureToBuy(buyNum)
                if (cfg.num1 > 0 and pNumTb[1] < cfg.num1*buyNum) or (cfg.num2 > 0 and pNumTb[2] < cfg.num2*buyNum) then
                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tipStr,30)
                    do return end
                end

                local function requestBackFun()
                    self:updateUI()
                end
                acTzjwVoApi:exchange(cfg.index,buyNum,requestBackFun)
            end
            -- print("~~~~~~~~~maxBuyNum: ", maxBuyNum)
            local costTb = {}
            if cfg.num1 > 0 then
                costTb.p1 = cfg.num1
            end
            if cfg.num2 > 0 then
                costTb.p2 = cfg.num2
            end
            -- smallDialog:showBuyPropsDialogWithSlider(self.layerNum+1,buyItem,costTb,sureToBuy,maxBuyNum,1,getlocal("code_gift"))
            require "luascript/script/game/scene/gamedialog/activityAndNote/acTzjw/acTzjwExchangeSDialog"
            local sd=acTzjwExchangeSDialog:new()
            sd:init(self.layerNum+1,buyItem,costTb,sureToBuy,maxBuyNum,1,getlocal("code_gift"))
        end
    end
end

function acTzjwTab4:getYPos(s4)
    local yPosOffset = 0
    if G_isIphone5() == true or G_isIphoneX() == true then
        yPosOffset = 1136 - 960
    end
    return s4 + yPosOffset / 2
end

function acTzjwTab4:hideMainUI()
end

function acTzjwTab4:updateUI()
    self.pNumTb=acTzjwVoApi:getPropNumTb()
    local hadNumLb1 = tolua.cast(self.bgLayer:getChildByTag(10),"CCLabelTTF")
    local hadNumLb2 = tolua.cast(self.bgLayer:getChildByTag(11),"CCLabelTTF")
    if hadNumLb1 then
        hadNumLb1:setString(FormatNumber(self.pNumTb[1]))
    end
    if hadNumLb2 then
        hadNumLb2:setString(FormatNumber(self.pNumTb[2]))
    end
    if self.tv then
        local recordPoint=self.tv:getRecordPoint()
        self.tv:reloadData()
        self.tv:recoverToRecordPoint(recordPoint)
    end
    if self.parentDialog then
        self.parentDialog:update()
    end
end

function acTzjwTab4:dispose()
    spriteController:removePlist("public/acpfzm.plist")
    spriteController:removeTexture("public/acpfzm.png")
    self.parentDialog = nil
    self.propItem1 = nil
    self.propItem2 = nil
    self.pNumTb = nil
    self.bigBg = nil
    self.tv = nil
end
