acFqdzzTab2 = commonDialog:new()

function acFqdzzTab2:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    self.isUseGem = false
    
    self.gboxSp = {}
    self.boxSp = {}
    self.boxSign = {}
    self.lightSp = {}
    self.lightSp1 = {}
    self.lightSpV5 = {}
    
    self.curChoose = 0
    
    self.Btns = {}
    self.costLbs = {}
    
    return nc
end

function acFqdzzTab2:init(layerNum, parent)
    self.bgLayer = CCLayer:create()
    self.layerNum = layerNum
    self.parent = parent
    
    local acVo = acFqdzzVoApi:getAcVo()
    self.vStr=""
    if acVo.appear>1 then
        self.vStr=acVo.appear
    end

    self:initView()
    return self.bgLayer
end

function acFqdzzTab2:getYPos(s4, s5)
    if G_isIphone5() == true or G_isIphoneX() == true then
        return s5
    else
        return s4
    end
end

function acFqdzzTab2:initView()
    local yPosOffset = 0
    if G_isIphone5() == true or G_isIphoneX() == true then
        yPosOffset = 1136 - 960
    end
    local vo=acFqdzzVoApi:getAcVo()
    local G_VisibleSizeHeight_Correction = G_VisibleSizeHeight - 13
    
    local bkg1Str,icon1Str,xxBkg

    if (vo.appear == 5) or (vo.appear == 6) then
        bkg1Str="acFqdzz_bg4.png"
        icon1Str="acFqdzz_item_icon"..self.vStr..".png"
        CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
        CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
        xxBkg = G_addSp(self.bgLayer, ccp(G_VisibleSizeWidth*0.5,G_VisibleSizeHeight - 160 - 280),"acFqdzz_bg4.png", {anchorCcp=ccp(0.5,1),childNum=0})
        CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
        CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
        -- xxBkg:setAnchorPoint(ccp(0.5, 1))
        -- xxBkg:setScaleX(640 / xxBkg:getContentSize().width)
        -- xxBkg:setScaleY(self:getYPos(xxBkg:getContentSize().height, xxBkg:getContentSize().height + 85) / xxBkg:getContentSize().height)
        -- xxBkg:setPosition(ccp(G_VisibleSizeWidth * 0.5, G_VisibleSizeHeight_Correction - self:getYPos(389, 389 + 40)))
    else
        bkg1Str="public/acFqdzz_bg"..self.vStr..".jpg"
        icon1Str="acFqdzz_item_icon"..self.vStr..".png"
        xxBkg = CCSprite:create(bkg1Str)

        xxBkg:setAnchorPoint(ccp(0.5, 1))
        if vo.appear == 7 or vo.appear == 8 then
            xxBkg:setScaleY(self:getYPos(xxBkg:getContentSize().height, xxBkg:getContentSize().height + 85) / xxBkg:getContentSize().height)
            xxBkg:setPosition(ccp(G_VisibleSizeWidth * 0.5, G_VisibleSizeHeight_Correction - self:getYPos(389, 389 + 40)))
            xxBkg:setPositionY(xxBkg:getPositionY() + 15) 
        else
            xxBkg:setPosition(G_VisibleSizeWidth * 0.5, G_VisibleSizeHeight-165)
        end
        self.bgLayer:addChild(xxBkg)
    end    

    if vo.isNewUI then
        if (vo.appear == 5) or (vo.appear == 6) then
            G_addSp(self.bgLayer, ccp(G_VisibleSizeWidth*0.5,G_VisibleSizeHeight - 160 - 10),"acFqdzz_v5_tab2_bkg.png", {anchorCcp=ccp(0.5,1)})
        elseif vo.appear >= 7 then
            G_addSp(self.bgLayer, ccp(G_VisibleSizeWidth*0.5,G_VisibleSizeHeight - 160),"acFqdzz_v"..self.vStr.."_tab2_bkg.png", {anchorCcp=ccp(0.5,1)})
        end
        local titleBg = LuaCCScale9Sprite:createWithSpriteFrameName("acFqdzz_title_bkg3.png", CCRect(20, 20, 1, 1), function () end)
        titleBg:setContentSize(CCSizeMake(630,300))
        titleBg:setAnchorPoint(ccp(0.5, 1))
        titleBg:setPosition(G_VisibleSizeWidth / 2, xxBkg:getPositionY())
        self.bgLayer:addChild(titleBg)
        if (vo.appear == 5) or (vo.appear == 6) or (vo.appear == 7) or (vo.appear == 8) then
            titleBg:setVisible(false)
        end
    elseif vo.appear==2 then
        xxBkg:setScaleY((G_VisibleSizeHeight-160-self:getYPos(118,150))/xxBkg:getContentSize().height)
        xxBkg:setPosition(G_VisibleSizeWidth * 0.5,G_VisibleSizeHeight-162)

        local titleBg = LuaCCScale9Sprite:createWithSpriteFrameName("ac_common_infoBkg1.png", CCRect(10, 10, 1, 1), function () end)
        titleBg:setContentSize(CCSizeMake(590,self:getYPos(225, 260)-58))
        titleBg:setAnchorPoint(ccp(0.5, 1))
        titleBg:setPosition(ccp(G_VisibleSizeWidth / 2, G_VisibleSizeHeight_Correction - self:getYPos(160, 157 + 5)-58))
        self.bgLayer:addChild(titleBg)
    elseif vo.appear==3 then
        xxBkg:setScaleY((G_VisibleSizeHeight-180-140+G_is5x(0,25))/xxBkg:getContentSize().height)
        xxBkg:setPosition(G_VisibleSizeWidth * 0.5,G_VisibleSizeHeight-180)

        local titleBg = LuaCCScale9Sprite:createWithSpriteFrameName("acFqdzz_title_bkg3.png", CCRect(20, 20, 1, 1), function () end)
        titleBg:setContentSize(CCSizeMake(620,self:getYPos(225, 260)-58))
        titleBg:setAnchorPoint(ccp(0.5, 1))
        titleBg:setPosition(ccp(G_VisibleSizeWidth / 2, G_VisibleSizeHeight_Correction - self:getYPos(160, 157 + 5)-58))
        self.bgLayer:addChild(titleBg)
    else
        local topBkg = G_addSp(self.bgLayer, ccp(G_VisibleSizeWidth*0.5,G_VisibleSizeHeight - 150),"acFqdzz_v"..self.vStr.."_tab2_bkg.png", {anchorCcp=ccp(0.5,1)})
        xxBkg:setPositionY(topBkg:getPositionY()-G_getH(topBkg))
    end
    
    
    local acVo = acFqdzzVoApi:getAcVo()
    local timeStr = activityVoApi:getActivityTimeStr(acVo.st, acVo.acEt-24*3600)
    local messageLabel = GetTTFLabel(getlocal("activity_timeLabel")..":"..timeStr, G_t5)
    messageLabel:setAnchorPoint(ccp(0.5, 0.5))
    messageLabel:setPosition(ccp(G_VisibleSizeWidth / 2, G_VisibleSizeHeight_Correction - self:getYPos(187, 187 + 5)+5))
    self.bgLayer:addChild(messageLabel,9)
    
    local function touch(tag, object)
        PlayEffect(audioCfg.mouseClick)
        
        local tabStr = {" ", getlocal("activity_fqdzz"..self.vStr.."_tab2_notice4", {acVo.partnerLimit}), " ", getlocal("activity_fqdzz"..self.vStr.."_tab2_notice3"), " ", getlocal("activity_fqdzz"..self.vStr.."_tab2_notice2"), " ", getlocal("activity_fqdzz"..self.vStr.."_tab2_notice1", {acVo.rLimit}), " "}
        local tabColor = {nil, nil, nil, nil, nil, nil, nil, nil, nil}
        local td = smallDialog:new()
        local dialog = td:init("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), nil, true, true, self.layerNum + 1, tabStr, 20, tabColor, nil, nil, true)
        sceneGame:addChild(dialog, self.layerNum + 1)
    end
    local menuItemDesc = GetButtonItem("new_info_btn.png","new_info_btn_down.png","new_info_btn_down.png", touch, nil, nil, 0)
    menuItemDesc:setAnchorPoint(ccp(0.5, 0.5))
    -- menuItemDesc:setScale(0.8)
    local menuDesc = CCMenu:createWithItem(menuItemDesc)
    menuDesc:setTouchPriority(-(self.layerNum - 1) * 20 - 5)
    menuDesc:setPosition(ccp(G_VisibleSizeWidth - 60, G_VisibleSizeHeight - 200))
    self.bgLayer:addChild(menuDesc,9)
    ------------------------------------------------
    
    -- local upBg = CCSprite:createWithSpriteFrameName("acFqdzz_up_bg.png")
    -- upBg:setAnchorPoint(ccp(0.5, 1))
    -- upBg:setPosition(ccp(G_VisibleSizeWidth / 2, G_VisibleSizeHeight_Correction - 220))
    -- self.bgLayer:addChild(upBg)
    
    local iconSp = CCSprite:createWithSpriteFrameName(icon1Str)
    iconSp:setScale(50 / iconSp:getContentSize().width)
    iconSp:setAnchorPoint(ccp(0.5, 0.5))
    iconSp:setPosition(ccp(60-20, G_VisibleSizeHeight_Correction - self:getYPos(238-18, 230-18 + 10)))
    self.bgLayer:addChild(iconSp,10)
    
    local iconLb = GetTTFLabel(getlocal("activity_fqdzz"..self.vStr.."_tomato_num", {acVo.tfqdzz_a1}), 18)
    iconLb:setAnchorPoint(ccp(0, 0.5))
    iconLb:setPosition(ccp(76-10, G_VisibleSizeHeight_Correction - self:getYPos(235-18, 230-18 + 10)))
    self.bgLayer:addChild(iconLb,10)
    -- iconLb:setColor(ccc3(243,209,92))
    self.iconLb=iconLb
    
    local function boxClickHandler(object, name, tag)
        PlayEffect(audioCfg.mouseClick)
        local acVo = acFqdzzVoApi:getAcVo()
        
        local function getBoxReward()
            if(acVo.sr[tag-1000] >= acVo.rGetLimit)then
                smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("activity_fqdzz_no_time"), 30)
                return
            end

            local function fqdzzRewardCallback(fn, data)
                local ret, sData = base:checkServerData(data)
                print_r(sData, "getBoxReward")
                if ret == true then
                    acVo:updateSpecialData(sData.data.fqdzz)
                    
                    if(acVo.giftList[tag - 1000].score)then
                        smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("activity_fqdzz"..self.vStr.."_add_tomato_score", {acVo.giftList[tag - 1000].score}), 30)
                    end
                    FormatItem2(sData.data.fqdzz.reward, true, true)
                    self:updateUI()
                end
            end
            socketHelper:fqdzz_sreward(tag - 1000, fqdzzRewardCallback)
        end
        
        local rewardDescStr = getlocal("alliance_rewardlist_pro")
        if(acVo.giftList[tag - 1000].score)then
            rewardDescStr = getlocal("activity_fqdzz"..self.vStr.."_add_tomato_score", {acVo.giftList[tag - 1000].score})
        end
        
        -- if(acVo.ar[tag - 1000] == 0 and acVo.tfqdzz_a1 >= acVo.giftList[tag - 1000].scoreNeed)then
        --     G_showReward(acVo.giftList[tag - 1000].r, self.layerNum + 1, CCSizeMake(600, 550), _, _, rewardDescStr, getlocal("ac_Gqlh_reward_title"), getBoxReward)
        -- else
        --     G_showReward(acVo.giftList[tag - 1000].r, self.layerNum + 1, CCSizeMake(600, 550), _, _, rewardDescStr)
        -- end

        local function confirm()
        end
        local ptb = {
            showProNum = true,
            okBtnStr = getlocal("confirm"),
            btnPicTb = {"newUI_btn5.png","newUI_btn5.png"},
            okFunc = confirm
        }
        if(acVo.ar[tag - 1000] == 0 and acVo.tfqdzz_a1 >= acVo.giftList[tag - 1000].scoreNeed)then
            ptb.okFunc = getBoxReward
            ptb.okBtnStr = getlocal("ac_Gqlh_reward_title")
            G_showReward6(self.layerNum+1, CCSizeMake(540, 651), rewardDescStr, acVo.giftList[tag - 1000].r, getlocal("super_weapon_challenge_reward_preview"), nil ,ptb)

        else
            ptb.okBtnStr = getlocal("confirm")
            G_showReward6(self.layerNum+1, CCSizeMake(540, 651), rewardDescStr, acVo.giftList[tag - 1000].r, getlocal("super_weapon_challenge_reward_preview"), nil ,ptb)
        end
    end
    
    local proBkg="acFqdzz_bar1.png"
    local pro="acFqdzz_bar2.png"
    -- local addx=-20
    local pointPic="acFqdzz_point.png"
    local posYtemp = 0
    if acVo.appear then
        proBkg="acFqdzz_v2_bar1.png"
        pro="acFqdzz_v2_bar2.png"
        -- addx=0
        pointPic="acFqdzz_v2_point.png"
        if (acVo.appear == 5) or (acVo.appear == 6) then
            proBkg="acFqdzz_bar1_v5.png"
            pro="acFqdzz_bar2_v5.png"
            -- addx=0
            pointPic="acFqdzz_v5_point.png"
            posYtemp = 20
        else
            proBkg="acFqdzz_bar1_v"..acVo.appear..".png"
            pro="acFqdzz_bar2_v"..acVo.appear..".png"
            -- addx=0
            pointPic="acFqdzz_v"..acVo.appear.."_point.png"
            posYtemp = 20
            
        end
    end

    AddProgramTimer(self.bgLayer, ccp(G_VisibleSizeWidth / 2-20, G_VisibleSizeHeight_Correction - self:getYPos(326-posYtemp, 326-posYtemp + 27)), 401, 402, "", proBkg, pro, 403)
    local timerSprite = tolua.cast(self.bgLayer:getChildByTag(401), "CCProgressTimer")
    local timerLabel = tolua.cast(timerSprite:getChildByTag(402), "CCLabelTTF")
    local timerSpriteBg = tolua.cast(self.bgLayer:getChildByTag(403), "CCProgressTimer")
    -- timerSprite:setPercentage(acVo.tfqdzz_a1 / acVo.giftList[#acVo.giftList].scoreNeed * 100)
    
    local giftLen=#acVo.giftList
    for i = 1, giftLen do
        -- local posX = 70 + acVo.giftList[i].scoreNeed / acVo.giftList[giftLen].scoreNeed * (640 - 70 * 2)
        local posX = 70 + (640 - 70 * 2) / #acVo.giftList * i - 20
        if acVo.appear==3 or acVo.appear==4 then
            posX = 91 + (640 - 91 * 2) / giftLen * i - 20
        elseif acVo.isNewUI then
            posX = 22 + (640 - 42 * 2) / giftLen * i - 20
        end

        if acVo.appear==3 or acVo.appear==4 then
            local iconBkg = CCSprite:createWithSpriteFrameName("Icon_BG.png")
            iconBkg:setPosition(ccp(posX, G_VisibleSizeHeight_Correction - self:getYPos(270-posYtemp, 270-posYtemp + 27)))
            iconBkg:setAnchorPoint(ccp(0.5, 0.5))
            iconBkg:setScale(0.8+i*0.05)
            self.bgLayer:addChild(iconBkg)
        end

        local iconStr = icon1Str
        if (acVo.appear >= 8 or acVo.appear == 4) then
            iconStr = "acFqdzz_giftBox"..acVo.appear..".png"
        end 

        if acVo.appear >= 4 and i==giftLen then
            posX = posX + 10
            iconStr = "acFqdzz_item_icon_final_"..acVo.appear..".png"
        end
        
        local gboxSp = CCSprite:createWithSpriteFrameName(iconStr)
        gboxSp:setPosition(ccp(posX, G_VisibleSizeHeight_Correction - self:getYPos(270-posYtemp, 270-posYtemp + 27)))
        gboxSp:setAnchorPoint(ccp(0.5, 0.5))
        self.bgLayer:addChild(gboxSp, 1)
        -- gboxSp:setScale(80 / gboxSp:getContentSize().width)
        self.gboxSp[i] = gboxSp
        
        local boxSp = LuaCCSprite:createWithSpriteFrameName(iconStr, boxClickHandler)
        boxSp:setTag(1000 + i)
        boxSp:setTouchPriority(-(self.layerNum - 1) * 20 - 5)
        boxSp:setAnchorPoint(ccp(0.5, 0.5))
        boxSp:setPosition(ccp(posX, G_VisibleSizeHeight_Correction - self:getYPos(270-posYtemp, 270-posYtemp + 27)))
        self.bgLayer:addChild(boxSp, 3)
        -- boxSp:setScale(80 / boxSp:getContentSize().width)
        self.boxSp[i] = boxSp

        if acVo.isNewUI then
            gboxSp:setScale(0.7+i*0.03)
            boxSp:setScale(0.7+i*0.03)
            if i==giftLen and (acVo.appear == 5 or acVo.appear == 6 or acVo.appear == 7 or acVo.appear == 8) then
                gboxSp:setScale(1+i*0.03)
                boxSp:setScale(1+i*0.03)
            end
        elseif acVo.appear==4 then
            gboxSp:setScale(0.8)
            boxSp:setScale(0.8)
        else
            gboxSp:setScale(0.8+i*0.05)
            boxSp:setScale(0.8+i*0.05)
        end
        
        local boxSign = CCSprite:createWithSpriteFrameName("acGqlh_sign.png")
        boxSign:setAnchorPoint(ccp(1, 0))
        boxSign:setPosition(ccp(posX + boxSp:getContentSize().width * (64 / boxSp:getContentSize().width) / 2, G_VisibleSizeHeight_Correction - self:getYPos(270-posYtemp, 270-posYtemp + 27) - gboxSp:getContentSize().height * (64 / boxSp:getContentSize().width) / 2))
        self.bgLayer:addChild(boxSign, 4)
        boxSign:setVisible(false)
        self.boxSign[i] = boxSign
        
        local numBg = CCSprite:createWithSpriteFrameName(pointPic)
        numBg:setAnchorPoint(ccp(0.5, 1))
        numBg:setPosition(ccp(posX, G_VisibleSizeHeight_Correction - self:getYPos(312-posYtemp, 312-posYtemp + 27)))
        self.bgLayer:addChild(numBg, 4)
        numBg:setScale(1.2)
        
        local numLb = GetTTFLabel(acVo.giftList[i].scoreNeed, 18)
        numLb:setAnchorPoint(ccp(0.5, 1))
        numLb:setPosition(ccp(posX, G_VisibleSizeHeight_Correction - self:getYPos(333-posYtemp, 333-posYtemp + 27)))
        numLb:setColor(ccc3(0,0,0))
        self.bgLayer:addChild(numLb, 4)
        
        --可领取特效 旧版
        local lightSp = CCSprite:createWithSpriteFrameName("AperturePhoto.png")
        lightSp:setAnchorPoint(ccp(0.5, 0.5))
        lightSp:setPosition(ccp(posX, G_VisibleSizeHeight_Correction - self:getYPos(270-posYtemp, 270-posYtemp + 27)))
        self.bgLayer:addChild(lightSp, 2)
        -- 缩放
        local lightScale = boxSp:getContentSize().width / lightSp:getContentSize().width
        lightSp:setScale(lightScale)
        local acRotate = CCRotateBy:create(2, 90)
        local acForever = CCRepeatForever:create(acRotate)
        lightSp:runAction(acForever)
        lightSp:setVisible(false)
        self.lightSp[i] = lightSp
        
        local lightSp1 = CCSprite:createWithSpriteFrameName("AperturePhoto.png")
        lightSp1:setAnchorPoint(ccp(0.5, 0.5))
        lightSp1:setPosition(ccp(posX, G_VisibleSizeHeight_Correction - self:getYPos(270-posYtemp, 270-posYtemp + 27)))
        self.bgLayer:addChild(lightSp1, 2)
        lightSp1:setScale(boxSp:getContentSize().width / lightSp1:getContentSize().width)
        local acRotate1 = CCRotateBy:create(2, -90)
        local acForever1 = CCRepeatForever:create(acRotate1)
        lightSp1:runAction(acForever1)
        lightSp1:setVisible(false)
        self.lightSp1[i] = lightSp1

        --可领取特效 V5
        lightSp:setOpacity(0)
        lightSp1:setOpacity(0)
        self.lightSpV5[i] = G_addOneEff(boxSp, ccp(G_getW(boxSp)/2,G_getH(boxSp)/2), 15, "acFqdzz_flick_", {anchorCcp=ccp(0.5,0.5),startIdx=1,isblend=true,blendInfo={GL_SRC_ALPHA,GL_ONE}})
    end
    
    ------------------------------------------------
    if vo.appear==2 then
        local midDescBkg = CCSprite:createWithSpriteFrameName("acFqdzz_xx2.png")
        midDescBkg:setAnchorPoint(ccp(0.5, 0.5))
        midDescBkg:setScaleY(G_getLS(1,1.5))
        midDescBkg:setPosition(G_VisibleSizeWidth*0.5, G_VisibleSizeHeight_Correction - self:getYPos(430, 410 + 70))
        self.bgLayer:addChild(midDescBkg)

        local midDescLb = GetTTFLabelWrap(getlocal("activity_fqdzz"..self.vStr.."_tab2_desc", {acVo.rLimit}), G_getLS(18,16), CCSizeMake(560, 0), kCCTextAlignmentCenter, kCCVerticalTextAlignmentCenter)
        midDescLb:setAnchorPoint(ccp(0.5, 0.5))
        midDescLb:setPosition(midDescBkg:getPositionX(),midDescBkg:getPositionY())
        self.bgLayer:addChild(midDescLb)
        midDescLb:setColor(G_orangeBtnColor)
    else
        local midDescLb = GetTTFLabelWrap(getlocal("activity_fqdzz"..self.vStr.."_tab2_desc", {acVo.rLimit}), G_getLS(18,16), CCSizeMake(560, 0), kCCTextAlignmentCenter, kCCVerticalTextAlignmentCenter)
        midDescLb:setAnchorPoint(ccp(0.5, 0.5))
        self.bgLayer:addChild(midDescLb,6)
        if vo.appear== 7 or vo.appear == 8 then
            midDescLb:setPosition(ccp(G_VisibleSizeWidth / 2, G_VisibleSizeHeight_Correction - self:getYPos(410, 410 + 45)))
            midDescLb:setPositionY(midDescLb:getPositionY( ) + 60)
        else
            midDescLb:setPosition(G_VisibleSizeWidth / 2, G_SH - 396)
        end
    end
    
    local maskSp1 = CCSprite:createWithSpriteFrameName("acSafeend_mask.png")
    maskSp1:setAnchorPoint(ccp(0, 1))
    self.bgLayer:addChild(maskSp1, 1)
    maskSp1:setOpacity(0)
    maskSp1:setPosition(ccp(0, G_VisibleSizeHeight_Correction - self:getYPos(389, 389 + 40)))
    maskSp1:setScaleY(self:getYPos(xxBkg:getContentSize().height, xxBkg:getContentSize().height + 85) / maskSp1:getContentSize().height)
    
    local maskSp2 = CCSprite:createWithSpriteFrameName("acSafeend_mask.png")
    maskSp2:setAnchorPoint(ccp(1, 1))
    self.bgLayer:addChild(maskSp2, 1)
    maskSp2:setPosition(ccp(G_VisibleSizeWidth, G_VisibleSizeHeight_Correction - self:getYPos(389, 389 + 40)))
    maskSp2:setScaleY(self:getYPos(xxBkg:getContentSize().height, xxBkg:getContentSize().height + 85) / maskSp2:getContentSize().height)
    maskSp2:setOpacity(0)
    
    ------------------------------------------------
    local btnLbColor = G_ColorWhite
    local btnY = G_VisibleSizeHeight_Correction - self:getYPos(770, 770 + 80)
    if vo.appear == 4 then
        btnY = G_SH - 800
    end
    local function changeBtn()
        PlayEffect(audioCfg.mouseClick)
        
        local function realSwitchSubTab(fn, data)
            local ret, sData = base:checkServerData(data)
            if ret == true and sData.data.fqdzz then
                acFqdzzVoApi:updateData(sData.data.fqdzz)
                self.curChoose = 0
                local sp = tolua.cast(self.bgLayer:getChildByTag(40000), "CCSprite")
                if(sp)then
                    sp:setPosition(ccp(9999, 0))
                end
                self:refreshTargets(1)
            end
        end
        socketHelper:fqdzz_refresh2(realSwitchSubTab)
    end
    if (vo.appear >= 4) then
        btnLbColor = G_ColorBlack
        changeBtn = GetButtonItem("acFqdzz_refresh_btn1_v5.png", "acFqdzz_refresh_btn2_v5.png", "acFqdzz_refresh_btn1_v5.png", changeBtn, 6, "", 22, 7)
    else
        changeBtn = GetButtonItem("acFqdzz_refresh_btn1.png", "acFqdzz_refresh_btn2.png", "acFqdzz_refresh_btn1.png", changeBtn, 6, "", 22, 7)
    end
    changeBtn:setAnchorPoint(ccp(0.5, 0.5))
    self.changeBtn = changeBtn
    local changeMenu = CCMenu:createWithItem(changeBtn)
    changeMenu:setTouchPriority(-(self.layerNum - 1) * 20 - 4)
    changeMenu:setPosition(ccp(G_VisibleSizeWidth / 2, btnY))
    self.bgLayer:addChild(changeMenu)
    
    local changeLb = GetTTFLabel(getlocal("activity_fqdzz_change"), G_t5)
    changeLb:setAnchorPoint(ccp(0.5, 0.5))
    changeLb:setColor(btnLbColor)
    self.bgLayer:addChild(changeLb)
    changeLb:setPosition(ccp(G_VisibleSizeWidth / 2, changeMenu:getPositionY()+10))
    ------------------------------------------------
    if vo.appear==3 or vo.appear==4 then
        local xxxSp = LuaCCSprite:createWithSpriteFrameName("acFqdzz_tomato_nameBkg3.png", function()end)
        xxxSp:setAnchorPoint(ccp(0, 0.5))
        xxxSp:setPosition(30, G_VisibleSizeHeight_Correction - self:getYPos(795, 795 + 115))
        self.bgLayer:addChild(xxxSp)
    end

    local memberLb = GetTTFLabelWrap(getlocal("activity_fqdzz"..self.vStr.."_member", {acVo.thrownum, acVo.partnerLimit}), 20, CCSizeMake(640, 0), kCCTextAlignmentLeft, kCCVerticalTextAlignmentCenter)
    memberLb:setAnchorPoint(ccp(0, 0.5))
    self.bgLayer:addChild(memberLb)
    memberLb:setPosition(ccp(33, G_VisibleSizeHeight_Correction - self:getYPos(795, 795 + 115)))
    
    ------------------------------------------------
    local checkX=G_getLS(525,400)
    local checkSp = CCSprite:createWithSpriteFrameName("newUI_select1.png")
    -- checkSp:setScale(0.8)
    checkSp:setAnchorPoint(ccp(1, 0.5))
    self.bgLayer:addChild(checkSp, 1)
    checkSp:setPosition(ccp(checkX, G_VisibleSizeHeight_Correction - self:getYPos(806, 806 + 120)))
    
    local function checkCallback()
        if(self.isUseGem == true)then
            self.isUseGem = false
            checkSp:setVisible(false)
        else
            self.isUseGem = true
            checkSp:setVisible(true)
        end
        self:updateUI()
    end
    local checkUnSp = LuaCCSprite:createWithSpriteFrameName("newUI_select2.png", checkCallback)
    -- checkUnSp:setScale(0.8)
    checkUnSp:setAnchorPoint(ccp(1, 0.5))
    self.bgLayer:addChild(checkUnSp)
    checkUnSp:setPosition(ccp(checkX, G_VisibleSizeHeight_Correction - self:getYPos(806, 806 + 120)))
    checkUnSp:setTouchPriority(-(self.layerNum - 1) * 20 - 4)
    
    local checkUnBigSp = LuaCCSprite:createWithSpriteFrameName("newUI_select2.png", checkCallback)
    checkUnBigSp:setScaleX(150 / checkUnBigSp:getContentSize().width)
    checkUnBigSp:setScaleY(100 / checkUnBigSp:getContentSize().height)
    checkUnBigSp:setAnchorPoint(ccp(0.5, 0.5))
    self.bgLayer:addChild(checkUnBigSp, 10)
    checkUnBigSp:setPosition(ccp(checkX+25, G_VisibleSizeHeight_Correction - self:getYPos(790, 790 + 120)))
    checkUnBigSp:setTouchPriority(-(self.layerNum - 1) * 20 - 4)
    checkUnBigSp:setOpacity(0)
    
    if(self.isUseGem == true)then
        checkSp:setVisible(true)
    else
        checkSp:setVisible(false)
    end
    
    local modeLb = GetTTFLabel(getlocal("activity_fqdzz_mode_name", {1 + acVo.critRate}), G_getLS(20,16))
    modeLb:setAnchorPoint(ccp(0.5, 0.5))
    self.bgLayer:addChild(modeLb, 3)
    modeLb:setPosition(ccp(checkX+25, G_VisibleSizeHeight_Correction - self:getYPos(775, 775 + 120)))
    modeLb:setColor(ccc3(243,209,92))
    
    local useGemLb = GetTTFLabel(getlocal("activity_fqdzz_use_gem", {acVo.critCost}), 20)
    useGemLb:setAnchorPoint(ccp(0, 0.5))
    self.bgLayer:addChild(useGemLb, 3)
    useGemLb:setPosition(ccp(checkX+35, G_VisibleSizeHeight_Correction - self:getYPos(806, 806 + 120)))
    
    local gemSp = CCSprite:createWithSpriteFrameName("IconGold.png")
    gemSp:setAnchorPoint(ccp(1, 0.5))
    self.bgLayer:addChild(gemSp, 3)
    gemSp:setPosition(ccp(checkX+35, G_VisibleSizeHeight_Correction - self:getYPos(806, 806 + 120)))
    ------------------------------------------------
    
    for i = 1, 3 do
        local gemsSp = CCSprite:createWithSpriteFrameName(icon1Str)
        gemsSp:setAnchorPoint(ccp(1, 0.5))
        self.bgLayer:addChild(gemsSp, 3)
        gemsSp:setPosition(ccp(99 + (i - 1) * 220 - 20, self:getYPos(100, 100 + 30)))
        gemsSp:setScale(50 / gemsSp:getContentSize().width)
        
        local costLb = GetTTFLabel(tostring(acVo.fqdzz_a1) .. "/"..tostring(acVo.throwNum[i]), 22)
        costLb:setAnchorPoint(ccp(0, 0.5))
        self.bgLayer:addChild(costLb, 3)
        costLb:setPosition(ccp(99 + (i - 1) * 220 - 20, self:getYPos(100, 100 + 30)))
        self.costLbs[i] = costLb
        
        local function btnCallback()
            if G_checkClickEnable() == false then
                do
                    return
                end
            else
                base.setWaitTime = G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)
            
            if(self.curChoose == 0)then
                if acVo.appear == 6 then
                    smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("activity_fqdzz6_need_choose"), 30)
                else
                    smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("activity_fqdzz_need_choose"), 30)
                end
                return
            end
            
            -- self:play(i, self.curChoose, 100)
            -- do return end
            
            if(next(acVo.alliance) == nil)then
                smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("activity_fqdzz_no_alliance"), 30)
                return
            end
            
            if(acVo.tfqdzz_a1 < acVo.rLimit)then
                smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("activity_fqdzz"..self.vStr.."_tab2_desc", {acVo.rLimit}), 30)
                return
            end
            
            local function fqdzzLottery()
                -- self:playV6(i, self.curChoose, 100, nil)
                local function fqdzzLotteryCallback(fn, data)
                    local ret, sData = base:checkServerData(data)
                    print_r(sData, "fqdzzLotteryCallback")
                    if ret == true then
                        acVo:updateSpecialData(sData.data.fqdzz)
                        FormatItem2(sData.data.fqdzz.reward, true, true)
                        
                        if(self.isUseGem == true)then
                            playerVoApi:setGems(playerVoApi:getGems() - acVo.critCost * acVo.throwNum[i])
                        end
                        
                        local function callback(...)
                            self:setBtnEnable(true)
                            self:updateUI()
                        end
                        
                        if acVo.appear == 5 then
                            self:playV5(i, self.curChoose, sData.data.fqdzz.getscore, callback)
                        elseif acVo.appear == 6 then
                            self:playV6(i, self.curChoose, sData.data.fqdzz.getscore, callback)
                        elseif acVo.appear == 4 then
                            self:playV4(i, self.curChoose, sData.data.fqdzz.getscore, callback)
                        else
                            self:play(i, self.curChoose, sData.data.fqdzz.getscore, callback)
                        end
                    end
                end
                socketHelper:fqdzz_throw(i, self.isUseGem, acVo.alliance[self.curChoose][1], acVo.alliance[self.curChoose][5], fqdzzLotteryCallback)
                self:setBtnEnable(false)
            end
            
            local function buyGems()
                G_closeAllCommonDialog()
                vipVoApi:showRechargeDialog(self.layerNum + 1)
            end
            
            local function touchBuy()
                fqdzzLottery()
            end
            
            if self.isUseGem == true and playerVo.gems < acVo.critCost * acVo.throwNum[i] then
                local num = acVo.critCost * acVo.throwNum[i] - playerVo.gems
                local smallD = smallDialog:new()
                smallD:initSureAndCancle("PanelHeaderPopup.png", CCSizeMake(550, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), buyGems, getlocal("dialog_title_prompt"), getlocal("gemNotEnough", {acVo.critCost * acVo.throwNum[i], playerVo.gems, num}), nil, self.layerNum + 1)
            elseif(acVo.fqdzz_a1 < acVo.throwNum[i])then
                smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("activity_fqdzz"..self.vStr.."_tomato_not_enough"), 30)
            else
                touchBuy()
            end
        end
        local btnStr = getlocal("activity_fqdzz_btn_txt", {acVo.throwNum[i]})
        if acVo.appear == 6 then
            btnStr = getlocal("activity_fqdzz6_btn_txt"..i)
        end
        local costBtn = GetButtonItem("newUI_btn5.png", "newUI_btn5.png", "newUI_btn5.png", btnCallback, 6, btnStr, 22, 7)
        costBtn:setAnchorPoint(ccp(0.5, 0.5))
        -- costBtn:setScale(0.85)
        self.Btns[i] = costBtn
        local costMenu = CCMenu:createWithItem(costBtn)
        costMenu:setTouchPriority(-(self.layerNum - 1) * 20 - 4)
        costMenu:setPosition(ccp(99 + (i - 1) * 220, self:getYPos(50, 50 + 20)))
        self.bgLayer:addChild(costMenu, 3)
    end

    -- 按钮下面的底
    if vo.appear >= 8 or vo.appear == 4 then
        local btnBg = G_addScale9Sp(self.bgLayer, ccp(0, -20), "new_build_bkg1.png", CCRect(110, 91, 1, 1), CCSizeMake(G_SW, 182), {anchorCcp=ccp(0,0)})
        if G_is5x(0, 1) == 1 then
            btnBg:setVisible(false)
        end
    end
    
    -----------------------------------------------------
    local maskBkg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png", CCRect(2, 2, 2, 2), function()end)
    maskBkg:setContentSize(CCSizeMake(G_VisibleSizeWidth, G_VisibleSizeHeight - 190))
    maskBkg:setAnchorPoint(ccp(0, 0))
    maskBkg:setPosition(ccp(9999, 20))
    maskBkg:setOpacity(200)
    self.bgLayer:addChild(maskBkg, 30)
    maskBkg:setTouchPriority(-(self.layerNum - 1) * 20 - 15)
    maskBkg:setIsSallow(true)
    self.maskBkg = maskBkg
    
    local maskLb = GetTTFLabel(getlocal("activity_over"), 30)
    maskLb:setAnchorPoint(ccp(0.5, 0.5))
    maskLb:setColor(G_ColorRed)
    maskLb:setPosition(ccp(maskBkg:getContentSize().width * 0.5, maskBkg:getContentSize().height * 0.5))
    maskBkg:addChild(maskLb)
    
    self:updateUI()
end

function acFqdzzTab2:setBtnEnable(state)
    for k, v in pairs(self.Btns) do
        v:setEnabled(state)
    end
    self.changeBtn:setEnabled(state)
end

function acFqdzzTab2:refreshTargets(play)
    local vo=acFqdzzVoApi:getAcVo()
    local pos = {{137, self:getYPos(628, 628 + 50)}, {320, self:getYPos(543, 543 + 50)}, {516, self:getYPos(628, 628 + 50)}}
    if vo.appear==2 then
        pos = {{pos[1][1],pos[1][2]+30}, {pos[2][1],pos[2][2]+60}, {pos[3][1],pos[3][2]+30}}
    elseif vo.appear==3 then
        pos = {{pos[1][1],pos[1][2]+G_is5x(60,45)}, {pos[2][1],pos[2][2]+G_is5x(90,75)}, {pos[3][1],pos[3][2]+G_is5x(60,45)}}
    elseif vo.appear==4 then
        pos = {{107, G_SH-653}, {317, G_SH-653+28}, {530, G_SH-653+4}}
    elseif vo.appear==8 then
        pos = {{pos[1][1],pos[1][2]-G_is5x(60,45)}, {pos[2][1],pos[2][2]-G_is5x(90,75)}, {pos[3][1],pos[3][2]-G_is5x(60,45)}}
    end
    local G_VisibleSizeHeight_Correction = G_VisibleSizeHeight - 13
    
    local sp = tolua.cast(self.bgLayer:getChildByTag(50000), "CCSprite")
    if(sp)then
        sp:removeFromParentAndCleanup(true)
    end
    
    local acVo = acFqdzzVoApi:getAcVo()
    if(next(acVo.alliance) == nil)then
        local maskLb = GetTTFLabel(getlocal("activity_fqdzz_no_alliance"), 30)
        maskLb:setAnchorPoint(ccp(0.5, 0.5))
        maskLb:setColor(G_ColorRed)
        maskLb:setPosition(ccp(G_VisibleSizeWidth / 2, G_SH-675))
        self.bgLayer:addChild(maskLb)
        maskLb:setTag(50000)
        
        local maskBkg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png", CCRect(2, 2, 2, 2), function()end)
        maskBkg:setContentSize(CCSizeMake(maskLb:getContentSize().width+50, maskLb:getContentSize().height+10))
        maskBkg:setAnchorPoint(ccp(0.5, 0.5))
        maskBkg:setPosition(ccp(maskLb:getContentSize().width / 2, maskLb:getContentSize().height / 2))
        maskBkg:setOpacity(255 * 0.60)
        maskLb:addChild(maskBkg, -1)
        do return end
    end
    
    if(play == 1)then
        self:setBtnEnable(false)
        local function btnChangeCallback()
            self:setBtnEnable(true)
            -- 这里会再次调用此函数并删除演员生成真正需要展示的图片
            self:updateUI()
        end
        
        local acArr = CCArray:create()
        local delay = CCDelayTime:create(1)
        acArr:addObject(delay)
        local callFunc2 = CCCallFuncN:create(btnChangeCallback)
        acArr:addObject(callFunc2)
        local seq = CCSequence:create(acArr)
        self.bgLayer:runAction(seq)
    end
    
    local function moveOut(sp)
        local function moveOutCallback()
            sp:removeFromParentAndCleanup(true)
        end
        
        local acArr = CCArray:create()
        local move = CCMoveBy:create(1, ccp(-640, 0))
        acArr:addObject(move)
        local callFunc2 = CCCallFuncN:create(moveOutCallback)
        acArr:addObject(callFunc2)
        local seq = CCSequence:create(acArr)
        sp:runAction(seq)
    end
    
    local sp = tolua.cast(self.bgLayer:getChildByTag(40000), "CCSprite")
    if(sp)then
        sp:removeFromParentAndCleanup(true)
    end
    for i = 1, #pos do
        for j = 1, 4 do
            local sp = tolua.cast(self.bgLayer:getChildByTag(40000 + 10 * i + j), "CCSprite")
            if(sp)then
                if(play == 1)then
                    moveOut(sp)
                else
                    sp:removeFromParentAndCleanup(true)
                end
            end
            
            -- 删除演员
            local sp = tolua.cast(self.bgLayer:getChildByTag(80000 + 10 * i + j), "CCSprite")
            if(sp)then
                sp:removeFromParentAndCleanup(true)
            end
        end
    end
    
    local targetSp = CCSprite:createWithSpriteFrameName(acVo.isNewUI and "acFqdzz_v2_tomato_sign.png" or "acFqdzz_tomato_sign.png")
    targetSp:setAnchorPoint(ccp(0.5, 0.5))
    self.bgLayer:addChild(targetSp, 1)
    targetSp:setTag(40000)
    if(self.curChoose == 0)then
        targetSp:setPosition(ccp(9999, 0))
    else
        if vo.appear==3 then
            targetSp:setPosition(ccp(pos[self.curChoose][1], G_VisibleSizeHeight_Correction - pos[self.curChoose][2]+ 25))
        elseif vo.appear==4 then
            targetSp:setPosition(ccp(pos[self.curChoose][1]+10, pos[self.curChoose][2] + 10))
        elseif vo.appear == 8 then
            targetSp:setPosition(ccp(pos[self.curChoose][1]-10, G_VisibleSizeHeight_Correction - pos[self.curChoose][2] + 10))
        else
            targetSp:setPosition(ccp(pos[self.curChoose][1], G_VisibleSizeHeight_Correction - pos[self.curChoose][2] - 60))
        end
    end
    
    local function moveIn(sp)
        local acArr = CCArray:create()
        local move = CCMoveBy:create(1, ccp(-640, 0))
        acArr:addObject(move)
        local seq = CCSequence:create(acArr)
        sp:runAction(seq)
    end
    
    local xPlayOffset = 0
    local tag = 40000
    if(play == 1)then
        xPlayOffset = 640
        tag = 80000 -- 实际上进场动画的精灵都是演员
    end

    local bkg2Str="acFqdzz_tomato_bg"..self.vStr..".png"
    
    self.bgNode={}
    self.allianceSp={}
    for i = 1, #acVo.alliance do
        local function targetClickCallback(...)
            if vo.appear==3 then
                targetSp:setPosition(ccp(pos[i][1], G_VisibleSizeHeight_Correction - pos[i][2] + 25))
            elseif vo.appear == 4 then
                targetSp:setPosition(ccp(pos[i][1]+10, pos[i][2]+10))
            elseif vo.appear == 8 then
                targetSp:setPosition(ccp(pos[i][1]-12, G_VisibleSizeHeight_Correction - pos[i][2] + 15))
            else
                targetSp:setPosition(ccp(pos[i][1], G_VisibleSizeHeight_Correction - pos[i][2] - 60))
            end

            if acVo.isNewUI then
                targetSp:setPosition(ccp(targetSp:getPositionX()+20, targetSp:getPositionY()))
            end
            self.curChoose = i
        end
        self.bgNode[i] = CCNode:create()
        -- self.bgNode:setPosition(G_SW/2,200+cellH-G_SH)
        self.bgLayer:addChild(self.bgNode[i])
        local tomatoBg = LuaCCSprite:createWithSpriteFrameName(bkg2Str, targetClickCallback)
        tomatoBg:setAnchorPoint(ccp(0.5, 0))
        tomatoBg:setPosition(ccp(0,0))
        self.bgNode[i]:addChild(tomatoBg)
        self.tomatoBg = tomatoBg
        tomatoBg:setTouchPriority(-(self.layerNum - 1) * 20 - 4)
        if vo.appear==3 then
            self.bgNode[i]:setPosition(ccp(pos[i][1] + xPlayOffset, G_VisibleSizeHeight_Correction - pos[i][2]+60 - 80))
        elseif vo.appear == 4 then
            self.bgNode[i]:setPosition(ccp(pos[i][1], pos[i][2]-83))
        else
            self.bgNode[i]:setPosition(ccp(pos[i][1] + xPlayOffset, G_VisibleSizeHeight_Correction - pos[i][2] - 80))
        end
        -- tomatoBg:setTag(tag + 10 * i + 1)
        self.bgNode[i]:setTag(tag + 10 * i + 1)
        
        local allianceData = acVo.alliance[i]
        
        local flagData = allianceData[4]
        if type(flagData)~="table" or next(flagData) == nil then
            flagData = {1, 1, 1, 1}
        end
        -- local flagData = Split(string.sub(allianceData[4], 2, -2),",")
        -- print_r(flagData)
        local allianceSp, allianceIcon = allianceFlagVoApi:getFlagOnWorldScene(tonumber(flagData[1]), tonumber(flagData[2]), tonumber(flagData[3]), tonumber(flagData[4]), 1)
        allianceSp:setScaleX(84*0.8 / allianceSp:getContentSize().width)
        allianceSp:setScaleY(110*0.8 / allianceSp:getContentSize().height)
        allianceSp:setAnchorPoint(ccp(0.5, 0))
        allianceSp:setPosition(ccp(-5,110))
        if vo.appear==6 then
            allianceSp:setPosition(ccp(-5,30))
        elseif vo.appear==7 then
            allianceSp:setPosition(ccp(10,20))
        elseif vo.appear== 4 then
            allianceSp:setPosition(ccp(10,100))
            allianceSp:setScaleX(84*0.6 / allianceSp:getContentSize().width)
            allianceSp:setScaleY(110*0.6 / allianceSp:getContentSize().height)
        elseif vo.appear == 8 then
            allianceSp:setPosition(ccp(-100, -50))
            allianceSp:setScaleX(84*0.45 / allianceSp:getContentSize().width)
            allianceSp:setScaleY(110*0.45 / allianceSp:getContentSize().height)
        end
        allianceIcon:setAnchorPoint(ccp(0.5, 0.5))
        allianceIcon:setPosition(allianceSp:getContentSize().width / 2, allianceSp:getContentSize().height / 2 + 15)
        allianceSp:addChild(allianceIcon, 1)
        local pole = CCSprite:createWithSpriteFrameName("alliancePole.png")
        pole:setPosition(allianceSp:getContentSize().width / 2, allianceSp:getContentSize().height + 12)
        pole:setAnchorPoint(ccp(0.5, 1))
        allianceSp:addChild(pole, -1)
        self.bgNode[i]:addChild(allianceSp)
        allianceSp:setTag(tag + 10 * i + 2)
        -- self.allianceSp[i] = allianceSp

        if acVo.appear==2 then
            local ah1=10
            local ah2=60
            tomatoBg:setPosition(ccp(pos[i][1] + xPlayOffset, G_VisibleSizeHeight_Correction - pos[i][2]+ah1))
            allianceSp:setPosition(ccp(pos[i][1] + xPlayOffset, G_VisibleSizeHeight_Correction - pos[i][2] + 10 + allianceSp:getContentSize().height / 2 * (110 / allianceSp:getContentSize().height)+ah2))
        elseif vo.appear==3 then
            local xxxSp = LuaCCSprite:createWithSpriteFrameName("acFqdzz_tomato_nameBkg3.png", function()end)
            xxxSp:setAnchorPoint(ccp(0.5, 0.5))
            xxxSp:setPosition(115,15)
            tomatoBg:addChild(xxxSp)
        end
        
        local nameLb = GetTTFLabel(allianceData[5] .. "-"..allianceData[2], G_getLS(20,18))
        nameLb:setAnchorPoint(ccp(0.5, 0.5))
        self.bgLayer:addChild(nameLb)
        nameLb:setPosition(ccp(pos[i][1] + xPlayOffset-8, G_VisibleSizeHeight_Correction - pos[i][2] - 52-30))
        nameLb:setTag(tag + 10 * i + 3)
        if vo.appear > 1 then
            nameLb:setColor(ccc3(233,144,75))
            if vo.appear == 8 then
                nameLb:setColor(ccc3(254,246,206))
            end
        else
            nameLb:setColor(ccc3(255,160,83))
        end
        
        local strml=getlocal("activity_fqdzz"..self.vStr.."_point",{allianceData[3]})
        local scoreLb = GetTTFLabel(strml, G_getLS(20, 18))
        scoreLb:setAnchorPoint(ccp(0.5, 0.5))
        self.bgLayer:addChild(scoreLb)
        scoreLb:setPosition(ccp(pos[i][1] + xPlayOffset-8, G_VisibleSizeHeight_Correction - pos[i][2] - 74-30))
        scoreLb:setTag(tag + 10 * i + 4)
        if vo.appear == 4 then
            nameLb:setPosition(ccp(pos[i][1] + 10, pos[i][2] - 98))
            nameLb:setFontSize(G_getLS(18, 16))
            scoreLb:setPosition(ccp(nameLb:getPositionX(), nameLb:getPositionY()-G_getH(nameLb)/2-12))
            scoreLb:setColor(G_ColorBlack)
        end
        
        if(play == 1)then
            moveIn(tomatoBg)
            moveIn(allianceSp)
            moveIn(nameLb)
            moveIn(scoreLb)
        end
    end
end

function acFqdzzTab2:play(throwType, target, score, callback)
    local vo=acFqdzzVoApi:getAcVo()
    local pos = {{137, self:getYPos(628, 628 + 100)}, {320, self:getYPos(543, 543 + 100)}, {516, self:getYPos(628, 628 + 100)}}
    if vo.appear==8 then
        pos = {{pos[1][1],pos[1][2]-G_is5x(60,45)}, {pos[2][1],pos[2][2]-G_is5x(90,75)}, {pos[3][1],pos[3][2]-G_is5x(60,45)}}
    end
    local G_VisibleSizeHeight_Correction = G_VisibleSizeHeight - 13
    local showNum = {1, 3, 5}
    local timeInterval = 0.14
    local tomatoScale = {1, 1, 1.25, 1.5, 1.8}

    local str = self.vStr
    if self.vStr == 7 then
        str = 3
    elseif self.vStr == 8 then
        str = ""
    end 
    local bkg3Str="acFqdzz_tomato_end"..str..".png"
    local flyStr="acFqdzz_tomato_fly"..str
    local boomStr="acFqdzz_tomato_boom"..str
    local boomLen=14
    if vo.appear>1 then
        boomLen=10
    end
    
    for i = 1, showNum[throwType] do
        local xOffset = math.random(-50, 50)
        local yOffset = math.random(-50, 50)
        --扔番茄
        local tomatoFlySp = CCSprite:createWithSpriteFrameName(flyStr.."1.png")
        tomatoFlySp:setAnchorPoint(ccp(0.5, 1))
        tomatoFlySp:setPosition(ccp(pos[target][1] + xOffset, G_VisibleSizeHeight_Correction - pos[target][2] + yOffset))
        self.bgLayer:addChild(tomatoFlySp, 10)
        tomatoFlySp:setScale(tomatoScale[i])
        tomatoFlySp:setVisible(false)
        
        local rewardArr = CCArray:create()
        for kk = 1, 4 do
            local nameStr = flyStr..kk..".png"
            local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
            rewardArr:addObject(frame)
        end
        local animation = CCAnimation:createWithSpriteFrames(rewardArr)
        animation:setDelayPerUnit(0.07)
        local tomatoFly = CCAnimate:create(animation)
        
        local function tomatoFlyShowCallback(...)
            tomatoFlySp:setVisible(true)
        end
        
        local function tomatoFlyCallback(...)
            tomatoFlySp:removeFromParentAndCleanup(true)
        end
        
        local acArr = CCArray:create()
        local delay = CCDelayTime:create(0.14 * (i - 1))
        acArr:addObject(delay)
        local callFunc = CCCallFuncN:create(tomatoFlyShowCallback)
        acArr:addObject(callFunc)
        acArr:addObject(tomatoFly)
        local callFunc2 = CCCallFuncN:create(tomatoFlyCallback)
        acArr:addObject(callFunc2)
        local seq = CCSequence:create(acArr)
        tomatoFlySp:runAction(seq)
        
        -- 番茄爆炸
        local tomatoBoomSp = CCSprite:createWithSpriteFrameName(boomStr.."1.png")
        tomatoBoomSp:setAnchorPoint(ccp(0.5, 0.5))
        tomatoBoomSp:setPosition(ccp(pos[target][1] + xOffset, G_VisibleSizeHeight_Correction - pos[target][2] + yOffset))
        self.bgLayer:addChild(tomatoBoomSp, 10)
        tomatoBoomSp:setVisible(false)
        tomatoBoomSp:setScale(tomatoScale[i])
        
        local rewardArr = CCArray:create()
        for kk = 1, boomLen do
            local nameStr = boomStr..kk..".png"
            local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
            rewardArr:addObject(frame)
        end
        local animation = CCAnimation:createWithSpriteFrames(rewardArr)
        animation:setDelayPerUnit(0.07)
        local tomatoBoom = CCAnimate:create(animation)
        
        local function tomatoShowCallback(...)
            tomatoBoomSp:setVisible(true)
        end
        
        local function tomatoBoomCallback(...)
            tomatoBoomSp:removeFromParentAndCleanup(true)
        end
        
        local acArr = CCArray:create()
        local delay = CCDelayTime:create(0.14 * (i - 1))
        acArr:addObject(delay)
        local delay = CCDelayTime:create(0.26)
        acArr:addObject(delay)
        local callFunc = CCCallFuncN:create(tomatoShowCallback)
        acArr:addObject(callFunc)
        acArr:addObject(tomatoBoom)
        local callFunc2 = CCCallFuncN:create(tomatoBoomCallback)
        acArr:addObject(callFunc2)
        local seq = CCSequence:create(acArr)
        tomatoBoomSp:runAction(seq)
        
        -- 番茄汁
        local tomatoEndSp = CCSprite:createWithSpriteFrameName(bkg3Str)
        tomatoEndSp:setAnchorPoint(ccp(0.5, 0.5))
        tomatoEndSp:setPosition(ccp(pos[target][1] + xOffset, G_VisibleSizeHeight_Correction - pos[target][2] + yOffset))
        self.bgLayer:addChild(tomatoEndSp, 10)
        tomatoEndSp:setVisible(false)
        tomatoEndSp:setScale(tomatoScale[i] * 0.5)
        
        local function tomatoEndShowCallback(...)
            tomatoEndSp:setVisible(true)
        end
        
        local function tomatoEndCallback(...)
            tomatoEndSp:removeFromParentAndCleanup(true)
            if(score ~= nil and score ~= 0 and i == showNum[throwType])then
                smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("activity_fqdzz"..self.vStr.."_add_tomato_score", {score}), 30)
            end
            if(callback)then
                callback()
            end
        end
        
        local acArr = CCArray:create()
        local delay = CCDelayTime:create(0.14 * (i - 1))
        acArr:addObject(delay)
        local delay = CCDelayTime:create(0.26 + 0.07)
        acArr:addObject(delay)
        local callFunc = CCCallFuncN:create(tomatoEndShowCallback)
        acArr:addObject(callFunc)
        local scaleTo = CCScaleTo:create(0.2, tomatoScale[i])
        acArr:addObject(scaleTo)
        local fadeOut = CCFadeOut:create(1.5)
        acArr:addObject(fadeOut)
        local callFunc2 = CCCallFuncN:create(tomatoEndCallback)
        acArr:addObject(callFunc2)
        local seq = CCSequence:create(acArr)
        tomatoEndSp:runAction(seq)
    end
end

function acFqdzzTab2:playV5(throwType, target, score, callback)
    local tempY = 420
    local pos = {{137, self:getYPos(628-tempY, 628-tempY + 100)}, {320, self:getYPos(713-tempY, 713-tempY + 100)}, {516, self:getYPos(628-tempY, 628-tempY + 100)}}

    local function tomatoEndCallback(...)
        self.quan:stopAllActions()
        self.quan:removeFromParentAndCleanup(true)
        if(score ~= nil and score ~= 0)then
            smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("activity_fqdzz"..self.vStr.."_add_tomato_score", {score}), 30)
        end
        if(callback)then
            callback()
        end
    end

    self.quan = CCNode:create()
    self.quan:setPosition(ccp(pos[target][1],pos[target][2]))
    self.bgLayer:addChild(self.quan,10)

    local box = CCSprite:createWithSpriteFrameName("acFqdzz_box.png")
    box:setAnchorPoint(ccp(0.5,0.5))
    box:setPosition(ccp(0,0))
    box:setOpacity(0)
    self.quan:addChild(box,10)
    local moveBy00=CCMoveBy:create(12/30,CCPointMake(0,20))
    local delay00=CCDelayTime:create(41/30)
    local fade00 = CCFadeTo:create(0,0)
    local fade01 = CCFadeTo:create(0.4,255)
    local fade02 = CCFadeTo:create(10/30,0)
    local acArr01=CCArray:create()
    acArr01:addObject(moveBy00)
    local seq01=CCSequence:create(acArr01)
    local acArr02=CCArray:create()
    acArr02:addObject(fade00)
    acArr02:addObject(fade01)
    acArr02:addObject(delay00)
    acArr02:addObject(fade02)
    local seq02=CCSequence:create(acArr02)
    box:runAction(seq01)
    box:runAction(seq02)


    local top = CCSprite:createWithSpriteFrameName("acFqdzz_top.png")
    top:setAnchorPoint(ccp(0.5,0.5))
    top:setPosition(ccp(-3.5,82))
    top:setOpacity(0)
    top:setScale(0.9)
    self.quan:addChild(top,12)
    local moveBy11=CCMoveBy:create(10/30,CCPointMake(0,-30))
    local delay10=CCDelayTime:create(23/30)
    local delay11=CCDelayTime:create(17/30)
    local scaleTo10=CCScaleTo:create(10/30, 1);
    local fade10 = CCFadeTo:create(0,0)
    local fade11 = CCFadeTo:create(10/30,255)
    local fade12 = CCFadeTo:create(10/30,0)
    local acArr11=CCArray:create()
    acArr11:addObject(delay10)
    acArr11:addObject(moveBy11)
    local seq11=CCSequence:create(acArr11)
    local acArr12=CCArray:create()
    acArr12:addObject(delay10)
    acArr12:addObject(fade10)
    acArr12:addObject(fade11)
    acArr12:addObject(delay11)
    acArr12:addObject(fade12)
    local seq12=CCSequence:create(acArr12)
    local acArr13=CCArray:create()
    acArr13:addObject(delay10)
    acArr13:addObject(scaleTo10)
    local seq13=CCSequence:create(acArr13)
    top:runAction(seq11)
    top:runAction(seq12)
    top:runAction(seq13)

    local mc = CCSprite:createWithSpriteFrameName("acFqdzz_mc"..throwType..".png")
    mc:setAnchorPoint(ccp(0.5,0.5))
    if throwType > 1 then
        mc:setPosition(ccp(-3.5,53))
    else
        mc:setPosition(ccp(-3.5,35))
    end
    mc:setOpacity(0)
    self.quan:addChild(mc,11)
    local scaleTo20=CCScaleTo:create(10/30, 1);
    local delay20=CCDelayTime:create(23/30)
    local fade20 = CCFadeTo:create(0,0)
    local fade21 = CCFadeTo:create(20/30,255)
    local fade22 = CCFadeTo:create(10/30,0)
    local acArr21=CCArray:create()
    acArr21:addObject(scaleTo20)
    local seq21=CCSequence:create(acArr21)
    local acArr22=CCArray:create()
    acArr22:addObject(fade20)
    acArr22:addObject(fade21)
    acArr22:addObject(delay20)
    acArr22:addObject(fade22)
    local seq22=CCSequence:create(acArr22)
    mc:runAction(seq21)
    mc:runAction(seq22)


    local delay=CCDelayTime:create(65/30)
    local callFuncShow=CCCallFunc:create(tomatoEndCallback)
    local acArrShow=CCArray:create()
    acArrShow:addObject(delay)
    acArrShow:addObject(callFuncShow)
    local seqShow=CCSequence:create(acArrShow)
    self.quan:runAction(seqShow)
end

function acFqdzzTab2:updateUI()
    local yPosOffset = 0
    if G_isIphone5() == true or G_isIphoneX() == true then
        yPosOffset = 1136 - 960
    end
    local acVo = acFqdzzVoApi:getAcVo()
    
    for i = 1, 3 do
        self.costLbs[i]:setString(tostring(acVo.fqdzz_a1) .. "/"..tostring(acVo.throwNum[i]))
    end
    
    if self.iconLb then
        self.iconLb:setString(getlocal("activity_fqdzz"..self.vStr.."_tomato_num", {acVo.tfqdzz_a1}))
    end

    for i = 1, #acVo.giftList do
        local gboxSp = self.gboxSp[i]
        local boxSp = self.boxSp[i]
        local boxSign = self.boxSign[i]
        local lightSp = self.lightSp[i]
        local lightSp1 = self.lightSp1[i]
        
        -- if(acVo.tfqdzz_a1 >= acVo.giftList[i].scoreNeed)then
        --     gboxSp:setVisible(false)
        --     boxSp:setVisible(true)
        -- else
        --     gboxSp:setVisible(true)
        --     boxSp:setVisible(false)
        -- end
        
        if(acVo.ar[i] == 1)then
            boxSign:setVisible(true)
            self.lightSpV5[i]:setVisible(false)
        end
        
        if(acVo.ar[i] == 0 and acVo.tfqdzz_a1 >= acVo.giftList[i].scoreNeed)then
            local time = 0.1
            local rotate1 = CCRotateTo:create(time, 30)
            local rotate2 = CCRotateTo:create(time, -30)
            local rotate3 = CCRotateTo:create(time, 20)
            local rotate4 = CCRotateTo:create(time, -20)
            local rotate5 = CCRotateTo:create(time, 0)
            local delay = CCDelayTime:create(1)
            local acArr = CCArray:create()
            acArr:addObject(rotate1)
            acArr:addObject(rotate2)
            acArr:addObject(rotate3)
            acArr:addObject(rotate4)
            acArr:addObject(rotate5)
            acArr:addObject(delay)
            local seq = CCSequence:create(acArr)
            local repeatForever = CCRepeatForever:create(seq)
            -- boxSp:runAction(repeatForever)
            
            lightSp:setVisible(true)
            lightSp1:setVisible(true)
            self.lightSpV5[i]:setVisible(true)
        else
            boxSp:stopAllActions()
            lightSp:setVisible(false)
            lightSp1:setVisible(false)
            boxSp:setRotation(0)
            self.lightSpV5[i]:setVisible(false)
        end
    end
    
    self:refreshTargets(0)
    
    local isStop = acFqdzzVoApi:isOver()
    if isStop == true then
        self.maskBkg:setPosition(ccp(0, 20))
    else
        self.maskBkg:setPosition(ccp(9999, 20))
    end
    ----------------------------------------------------
    local timerSprite = tolua.cast(self.bgLayer:getChildByTag(401), "CCProgressTimer")
    local timerLabel = tolua.cast(timerSprite:getChildByTag(402), "CCLabelTTF")
    local timerSpriteBg = tolua.cast(self.bgLayer:getChildByTag(403), "CCProgressTimer")
    
    local curInterval = 0
    for i = 1, #acVo.giftList do
        if(acVo.tfqdzz_a1 > acVo.giftList[i].scoreNeed)then
            curInterval = i
        else
            break
        end
    end
    local a, b = 0, 0
    if(curInterval == 0)then
        a = acVo.tfqdzz_a1
        b = acVo.giftList[curInterval + 1].scoreNeed
    elseif(curInterval == #acVo.giftList)then
    else
        a = acVo.tfqdzz_a1 - acVo.giftList[curInterval].scoreNeed
        b = acVo.giftList[curInterval + 1].scoreNeed - acVo.giftList[curInterval].scoreNeed
    end
    local curInterval = curInterval + a / b
    timerSprite:setPercentage(curInterval / #acVo.giftList * 100)
end



function acFqdzzTab2:dispose()
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
end

-- 扔水球的
function acFqdzzTab2:playV4(throwType, target, score, callback)
    local boomPos = {ccp(106, G_SH-653), ccp(316, G_SH-625), ccp(534, G_SH-649)}
    local flyShowInfo = { -- 每个按钮对应三个板子的旋转角度和缩放
        {{0.75, 1, ccp(120, G_SH-850)}, {0.84, 26, ccp(234, G_SH-840)}, {1, 46, ccp(354, G_SH-851)}}, -- 按钮一
        {{0.82, -23, ccp(207, G_SH-850)}, {0.78, 3, ccp(321, G_SH-836)}, {0.82, 30, ccp(440, G_SH-850)}}, -- 按钮二
        {{1, -40, ccp(296, G_SH-847)}, {0.85, -19, ccp(410, G_SH-835)}, {0.75, 6, ccp(526, G_SH-847)}} -- 按钮三
    }
    local boomSp = G_addSp(self.bgLayer, boomPos[target],"acFqdzz_tomato_boom40.png", {anchorCcp=ccp(0.5, 0.5),childNum=5})
    G_setBlendFunc(boomSp,GL_SRC_ALPHA,GL_ONE)
    boomSp:setVisible(false)

    local function tomatoEndCallback(...)
        boomSp:stopAllActions()
        boomSp:removeFromParentAndCleanup(true)
        if(score ~= nil and score ~= 0)then
            smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("activity_fqdzz"..self.vStr.."_add_tomato_score", {score}), 30)
        end
        if(callback)then
            callback()
        end
    end
    local function showBoom()
        boomSp:setVisible(true)
    end

    local flySp = G_addOneEff(self.bgLayer, flyShowInfo[throwType][target][3], 12, "acFqdzz_tomato_fly4",{delay=0.1,isblend=true,isOne=true,startIdx=0,childNum=4,blendInfo={GL_SRC_ALPHA,GL_ONE}})
    if flyShowInfo[throwType][target][1] then
        flySp:setScale(flyShowInfo[throwType][target][1])
    end
    if flyShowInfo[throwType][target][2] then
        flySp:setRotation(flyShowInfo[throwType][target][2])
    end
    local imgSeq = G_getImageSequenceAnimate("acFqdzz_tomato_boom4", 0, 8, 0.1)
    boomSp:runAction(G_getActionSequence({CCDelayTime:create(0.8), CCCallFunc:create(showBoom), imgSeq, CCCallFunc:create(tomatoEndCallback)}))
end

function acFqdzzTab2:playV6(throwType, target, score, callback)
    local tempY = 420
    local pos = {{137, self:getYPos(628-tempY, 628-tempY + 100)}, {320, self:getYPos(713-tempY, 713-tempY + 100)}, {516, self:getYPos(628-tempY, 628-tempY + 100)}}

    local function tomatoEndCallback(...)
        self.quan:stopAllActions()
        self.quan:removeFromParentAndCleanup(true)
        if(score ~= nil and score ~= 0)then
            smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("activity_fqdzz"..self.vStr.."_add_tomato_score", {score}), 30)
        end
        if(callback)then
            callback()
        end
    end

    self.quan = CCNode:create()
    self.quan:setPosition(ccp(pos[target][1],pos[target][2]))
    self.bgLayer:addChild(self.quan,10)

    local moveTime = 0.3
    local delay1=CCDelayTime:create(1+moveTime)
    local callFunc1=CCRotateBy:create(0.1,-2)
    local callFunc2=CCRotateBy:create(0.2,4)
    local callFunc3=CCRotateBy:create(0.2,-4)
    local callFunc4=CCRotateBy:create(0.2,4)
    local callFunc5=CCRotateBy:create(0.1,-2)
    local acArr1=CCArray:create()
    acArr1:addObject(delay1)
    acArr1:addObject(callFunc1)
    acArr1:addObject(callFunc2)
    acArr1:addObject(callFunc3)
    acArr1:addObject(callFunc4)
    acArr1:addObject(callFunc5)
    local seq1=CCSequence:create(acArr1)
    self.bgNode[target]:runAction(seq1)
    -- local acArr2=CCArray:create()
    -- acArr2:addObject(delay1)
    -- acArr2:addObject(callFunc1)
    -- acArr2:addObject(callFunc2)
    -- acArr2:addObject(callFunc3)
    -- acArr2:addObject(callFunc4)
    -- acArr2:addObject(callFunc5)
    -- local seq2=CCSequence:create(acArr2)
    -- self.allianceSp[target]:runAction(seq2)


    local bb = CCSprite:createWithSpriteFrameName("acFqdzz_bb"..throwType..".png")
    bb:setAnchorPoint(ccp(0.5,0.5))
    bb:setPosition(ccp(0,-50))
    bb:setScale(0.1)
    self.quan:addChild(bb,11)
    local scaleTo20=CCScaleTo:create(5/30, 1);
    local delay20=CCDelayTime:create(25/30)
    local scaleTo21=CCScaleTo:create(0, 1.25);
    local scaleTo22=CCScaleTo:create(moveTime, 0);
    local moveBy20=CCMoveBy:create(5/30,CCPointMake(0,-50))
    local delay21=CCDelayTime:create(25/30)
    local moveBy21=CCMoveBy:create(0,CCPointMake(0,45))
    local moveBy22=CCMoveBy:create(moveTime/2,CCPointMake(0,360))
    local moveBy23=CCMoveBy:create(moveTime/2,CCPointMake(0,-170))
    local acArr21=CCArray:create()
    acArr21:addObject(scaleTo20)
    acArr21:addObject(delay20)
    acArr21:addObject(scaleTo21)
    acArr21:addObject(scaleTo22)
    local seq21=CCSequence:create(acArr21)
    local acArr22=CCArray:create()
    acArr22:addObject(moveBy20)
    acArr22:addObject(delay21)
    acArr22:addObject(moveBy21)
    acArr22:addObject(moveBy22)
    acArr22:addObject(moveBy23)
    local seq22=CCSequence:create(acArr22)
    bb:runAction(seq21)
    bb:runAction(seq22)

    local function playAni()
        if throwType == 1 then
            G_addOneEff(self.quan, ccp(0,230), 13, "ac_fqdzz_v6_type1_",{delay=0.05,isblend=true,isOne=true,startIdx=0,blendInfo={GL_SRC_ALPHA,GL_ONE}})
        else
            G_addOneEff(self.quan, ccp(0,230), 12, "ac_fqdzz_v6_type"..throwType.."A_",{delay=0.05,isblend=true,isOne=true,startIdx=0,blendInfo={GL_SRC_ALPHA,GL_ONE}})
            G_addOneEff(self.quan, ccp(0,230), 12, "ac_fqdzz_v6_type"..throwType.."B_",{delay=0.05,isblend=true,isOne=true,startIdx=0,blendInfo={GL_SRC_ALPHA,GL_ONE}})
        end
    end
    local delayX=CCDelayTime:create(1+moveTime)
    local callFuncShowX=CCCallFunc:create(playAni)
    local acArrShowX=CCArray:create()
    acArrShowX:addObject(delayX)
    acArrShowX:addObject(callFuncShowX)
    local seqShowX=CCSequence:create(acArrShowX)
    self.quan:runAction(seqShowX)


    local delay=CCDelayTime:create(65/30)
    local callFuncShow=CCCallFunc:create(tomatoEndCallback)
    local acArrShow=CCArray:create()
    acArrShow:addObject(delay)
    acArrShow:addObject(callFuncShow)
    local seqShow=CCSequence:create(acArrShow)
    self.quan:runAction(seqShow)
end