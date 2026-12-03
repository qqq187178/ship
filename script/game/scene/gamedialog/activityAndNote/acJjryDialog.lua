acJjryDialog=commonDialog:new()

function acJjryDialog:new()
    local nc = {}
    setmetatable(nc, self)
	self.__index=self
    G_ap("public/acTjlb/acTjlb")    --购买按钮
    G_ap("public/acZjbp/acZjbp")    --排行底图
    G_ap("public/acYjxd/acYjxd1")  -- 排行图标
    G_ap("public/acFtyx/acFtyx1")
    G_ap("public/acFtyx/acFtyx2")  
    G_ap("public/acFtyx/acFtyxEffect1")
    G_ap("public/acFtyx/acFtyxEffect2")
    G_ap("public/acFtyx/acFtyxEffect3")
    G_ap("public/acJjry/acJjry")
    G_ap("public/acJjry/acJjry2")
    G_ap("public/acJjry/acJjry3")
    G_ap("public/acJjry/acJjryEffect")
    G_ap("public/acJszlg/acJszlgImages")
    G_ap("public/acBbw/acBbwImages2021")
    G_ap("public/acJszlg/acJszlgEff")       --任务宝箱特效
    G_ap("public/acJszlg/acJszlgImages")
    G_ap("public/acJtzdy/acJtzdyImage")     --排行奖励预览资源
    nc.btnArr = {}
	return nc
end	

function acJjryDialog:initBg()
    local function redFunc()
        self:refreshRedPoint()
    end

    self.redFunc = redFunc

    local function closeFunc()
        self:close()
    end

    self.closeFunc = closeFunc
    eventDispatcher:addEventListener("jjry.close",self.closeFunc)
    eventDispatcher:addEventListener("jjry.redPoint",self.redFunc)
    if self.panelLineBg then
        self.panelLineBg:setVisible(false)
    end
    self.vo= acJjryVoApi:getAcVo()
    local str = "public/acJjry/ac_jjry_bg.jpg"
    local tbstr = "ac_jjry_info_des"
    if self.vo and self.vo.appear and self.vo.appear >= 2 then
        str = "public/acJjry/ac_jjry_bg_v" ..self.vo.appear .. ".jpg"
        tbstr = "ac_jjry_info_des_v" ..self.vo.appear .. "_"
    end 
    local xxBkg = G_addSp_noPlist(self.bgLayer, str, ccp(0,G_SH - 80), {anchorCcp=ccp(0,1), childNum=0, noTouch=true})
    self.bkg = xxBkg

    if self.vo and self.vo.appear and self.vo.appear == 3 then

        G_ap("public/acJjry/acJjry4")

        G_addSp_noPlist(xxBkg, "public/acJjry/ac_jjry_body_v3.png", ccp(G_getW(xxBkg)/2,G_getH(xxBkg)-40), {anchorCcp=ccp(0.5,1), childNum=1, noTouch=true})

        G_addOneEff(xxBkg, ccp(335,G_getH(xxBkg) - 485), 10, "ac_jjry_effect_fire", {delay=0.15,scale=2,blendInfo={GL_SRC_ALPHA,GL_ONE},childNum=0,})

        local glowSp1 = G_addSp(xxBkg, ccp(135, G_getH(xxBkg) - 300), "ac_jjry_effect_ice1.png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=2})
        G_setBlendFunc(glowSp1, GL_SRC_ALPHA, GL_ONE)
        glowSp1:setOpacity(0)

        local delayTime1 = CCDelayTime:create(0.49)
        local fade1 = CCFadeIn:create(0.01)
        local action = G_getImageSequenceAnimate("ac_jjry_effect_ice", 1, 6, 0.1)
        local fade2 = CCFadeOut:create(0.01)
        local delayTime2 = CCDelayTime:create(3 - 0.49 - (0.01 * 2) - (0.1*6)) 
        local seq = G_getActionSequence({delayTime1,fade1,action,fade2,delayTime2})
        glowSp1:runAction(CCRepeatForever:create(seq))
    elseif self.vo and self.vo.appear and self.vo.appear == 4 then
        local addY = -100
        G_ap("public/acJjry/acJjry5")
        G_ap("public/acJjry/acJjry6")
        G_ap("public/acNewUI")
        G_addOneEff(xxBkg, ccp(320,G_getH(xxBkg) - 392 +addY), 10, "ac_jjry_effect_sh", {delay=0.2,scale=1,isblend=false,childNum=0,})
        G_addOneEff(xxBkg, ccp(320,G_getH(xxBkg) - 392 +addY), 10, "ac_jjry_effect_hx", {delay=0.2,scale=1,blendInfo={GL_SRC_ALPHA,GL_ONE},childNum=0,})

        local bodySp = G_addSp_noPlist(xxBkg, "public/acJjry/ac_jjry_body_v4.png", ccp(G_getW(xxBkg)/2,G_getH(xxBkg)-40 +addY), {anchorCcp=ccp(0.5,1), childNum=1, noTouch=true})

        local moveBy1 = CCMoveBy:create(1,ccp(0,20))
        local moveBy2 = CCMoveBy:create(1,ccp(0,-20))

        local acArr = CCArray:create()
        acArr:addObject(moveBy1)
        acArr:addObject(moveBy2)

        local seq=CCSequence:create(acArr)
        local repeatForever=CCRepeatForever:create(seq)
        bodySp:runAction(repeatForever)


        G_addSp(self.bgLayer, ccp(0,0), "ac_newBkg.jpg", {anchorCcp=ccp(0,0), childNum=1})

        G_addOneEff(xxBkg, ccp(320,G_getH(xxBkg) - 289 +addY), 10, "ac_jjry_effect_hd", {delay=0.1,scale=1,blendInfo={GL_SRC_ALPHA,GL_ONE},childNum=5,})
        local effSp = G_addOneEff(xxBkg, ccp(320,G_getH(xxBkg) - 289 +addY), 10, "ac_jjry_effect_hd", {delay=0.1,scale=1,blendInfo={GL_SRC_ALPHA,GL_ONE},childNum=5,})
        effSp:setFlipX(true)
    elseif self.vo and self.vo.appear and self.vo.appear == 5 then
        local addY = -100
        G_ap("public/acJjry/acJjry7")
        G_ap("public/acJjry/acJjry8")
        G_ap("public/acNewUI")
        G_addOneEff(xxBkg, ccp(320,G_getH(xxBkg) - 392 +addY), 20, "ac_jjry_eff_v5_sd", {delay=0.1,scale=2,isblend=false,childNum=0})
        local bodySp = G_addSp_noPlist(xxBkg, "public/acJjry/ac_jjry_body_v5.png", ccp(G_getW(xxBkg)/2,G_getH(xxBkg)-40 +addY+150), {anchorCcp=ccp(0.5,1), childNum=1, noTouch=true})
        G_addOneEff(xxBkg, ccp(320,G_getH(xxBkg) - 392 +addY), 10, "ac_jjry_eff_v5_shl", {delay=0.1,scale=1,isblend=false,childNum=2})
        G_addOneEff(xxBkg, ccp(320,G_getH(xxBkg) - 392 +addY), 10, "ac_jjry_eff_v5_shr", {delay=0.1,scale=1,isblend=false,childNum=3})
        G_addSp(xxBkg, ccp(320,G_getH(xxBkg) - 392 +addY), "ac_jjry_eff_v5_sh.png", {anchorCcp=ccp(0.5,0.5), childNum=5})
        
    end
   
    local timeTips=GetTTFLabel(getlocal("activity_timeLabel") .. " :",G_getLS(20,16))
    timeTips:setColor(ccc3(101,227,254))
    timeTips:setAnchorPoint(ccp(0.5,0.5))
    timeTips:setPosition(ccp(G_SW / 2,G_SH - 90))
    self.bgLayer:addChild(timeTips,5)

    local timeStr=activityVoApi:getActivityTimeStr(self.vo.st,self.vo.et - 86400)
    local timeLabel=GetTTFLabel(timeStr,G_getLS(20,16))
    timeLabel:setAnchorPoint(ccp(0.5,0.5))
    timeLabel:setPosition(ccp(G_SW / 2,G_getPy(timeTips) - 22))
    self.bgLayer:addChild(timeLabel,5)
    self.timeLabel = timeLabel

    local tb = {childNum = 5,anchorCcp = ccp(1, 0.5)}
    G_addInfoBtn(self.bgLayer, self.layerNum,ccp(G_SW - 18, G_SH-105), 2, tbstr,tb)

    self:updateUI()
    acJjryVoApi:resetGiftPoint()
    self:refreshRedPoint()
end

function acJjryDialog:showCompleted()
    local function jjryRefreshCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true and sData.data.jjry then
            acJjryVoApi:updateData(sData.data.jjry)
        end
    end
    socketHelper:jjry_refresh(jjryRefreshCallBack)
end

function acJjryDialog:updateUI()

    local MH = 1136
    self.btnCfgArr = {
        {rpos=ccp(111.5,57.8),pos=ccp(168.5,G_SH - (MH - 272)),tpos=ccp(88,-14.5),txt = getlocal("ac_jjry_btn_draw"),img = "ac_jjry_btn_draw.png"},          --抽奖活动
        {rpos=ccp(-109.5,56.5),pos=ccp(473.5,G_SH - (MH - 272)),tpos=ccp(-84.5,-13.5),txt = getlocal("ac_jjry_btn_gift"),img = "ac_jjry_btn_gift.png"},       --礼包活动
        {rpos=ccp(2,94),pos=ccp(144,G_SH - (MH - 450.5)),tpos=ccp(-16,-59),txt = getlocal("ac_jjry_btn_rank"),img = "ac_jjry_btn_rank.png"},               --排行榜
        {rpos=ccp(2,92.8),pos=ccp(496,G_SH - (MH - 450.5)),tpos=ccp(19,-58.5),txt = getlocal("ac_jjry_btn_task"),img = "ac_jjry_btn_task.png"},          --任务活动
    }

    local function BtnCallback(idx)
        local able = acJjryVoApi:acIsStop()
        if idx == 1 or idx == 2 or idx == 4 then
            if able then
                G_showTipsDialog(getlocal("activity_over"))
                return 
            end
        end
        if idx == 1 then --抽奖活动
            acJjryVoApi:showJjryDrawDialog(self.layerNum + 1)
        elseif idx == 2 then
            acJjryVoApi:showJjryGiftDialog(self.layerNum + 1)
        elseif idx == 3 then
            local function jjryRanklinstCallBack(fn, data)
                local ret, sData = base:checkServerData(data)
                if ret == true and sData.data.jjry then
                    acJjryVoApi:updateData(sData.data.jjry)
                    acJjryVoApi:showJjryRankDialog(self.layerNum + 1)
                end
            end
            socketHelper:jjry_ranklist(jjryRanklinstCallBack)
        elseif idx == 4 then
            acJjryVoApi:showJjryTaskDialog(self.layerNum + 1)
        end
    end
    self.vo = acJjryVoApi:getAcVo()
    for key, value in pairs(self.btnCfgArr) do
        local img = value.img
        if self.vo and self.vo.appear and self.vo.appear >= 2 then
            img = img:gsub(".png", "_v" .. self.vo.appear .. ".png")
        end
        local btn = G_addBtn(self.bgLayer, self.layerNum, value.pos, "", img, img, BtnCallback, {anchorCcp=ccp(0.5,0.5), tag=key, childNum=2})
        local bw,bh = G_getW(btn) / 2, G_getH(btn) / 2
        local btnlb = G_addWrapLb(btn,ccp(value.tpos.x +bw, value.tpos.y +bh),value.txt,G_getLS(18,16),120,{anchorCcp=ccp(0.5, 0.5),lbType="center"})
        local redPoint = G_addSp(btn, ccp(value.rpos.x +bw, value.rpos.y +bh), "newNumBg.png", {anchorCcp=ccp(0.5, 0.5)})
        redPoint:setVisible(false)
        self.btnArr[key] = {redPoint = redPoint}
    end

    local function boxBtnfunc()
        -- body
        local able = acJjryVoApi:acIsStop()
        if able then
            G_showTipsDialog(getlocal("activity_over"))
            return 
        end
        local params = {
            layerNum = self.layerNum + 5
        }
        acJjryVoApi:showJjryBoxDialog(params)
    end
    local str = "ac_jjry_btn_box.png"
    if self.vo and self.vo.appear and self.vo.appear >= 2 then
        str = "ac_jjry_btn_box_v" ..self.vo.appear .. ".png"
    end
    local boxBtn = G_addBtn(self.bgLayer, self.layerNum,ccp(68,G_SH - (MH - 951)), "", str, str,boxBtnfunc,{anchorCcp=ccp(0.5,0.5), tag=0, childNum=2})
    local boxEffect = G_addOneEff(self.bgLayer, ccp(68,G_SH - 170), 10, "ac_jjry_eff_box_", {delay = 0.1,scale=1,blendInfo={GL_SRC_ALPHA,GL_ONE}})
    local boxRedPoint = G_addSp(boxBtn,ccp(110,90), "newNumBg.png", {anchorCcp=ccp(0.5, 0.5)})
    boxRedPoint:setVisible(false)
    self.boxRedPoint = boxRedPoint
end

function acJjryDialog:refreshRedPoint()
    for key, value in pairs(self.btnArr) do
        if key == 1 then
            local cur,max = acJjryVoApi:getDrawProRewardNum()
            value.redPoint:setVisible(cur >= max)
        elseif key == 2 then
            local able ,sub= acJjryVoApi:giftCanReward()
            value.redPoint:setVisible(able)
        elseif key == 4 then
            local able  = acJjryVoApi:getTaskRedPoint()
            value.redPoint:setVisible(able)
        end
    end
    local able1 = acJjryVoApi:getGiftBoxCanReward()
    local able2 = acJjryVoApi:giftCanReward2()
    if tolua.cast(self.boxRedPoint, "CCSprite") ~= nil then
        self.boxRedPoint:setVisible(able1 or able2)
    end
end

function acJjryDialog:dispose()
    G_rp("public/acTjlb/acTjlb")    --购买按钮
    G_rp("public/acZjbp/acZjbp")    --排行底图
    G_rp("public/acYjxd/acYjxd1")  -- 排行图标
    G_rp("public/acFtyx/acFtyx1")
    G_rp("public/acFtyx/acFtyx2")
    G_rp("public/acFtyx/acFtyxEffect1")
    G_rp("public/acJjry/acJjry")
    G_rp("public/acJjry/acJjry2")
    G_rp("public/acJjry/acJjry3")
    G_rp("public/acJjry/acJjryEffect")
    G_rp("public/acJszlg/acJszlgImages")
    G_rp("public/acBbw/acBbwImages2021")
    G_rp("public/acFtyx/acFtyxEffect2")
    G_rp("public/acFtyx/acFtyxEffect3")
    G_rp("public/acJszlg/acJszlgEff")       --任务宝箱特效
    G_rp("public/acJszlg/acJszlgImages")
    G_rp("public/acJtzdy/acJtzdyImage")     --排行奖励预览资源

    local str = "public/acJjry/ac_jjry_bg.jpg"
    if self.vo and self.vo.appear and self.vo.appear >= 2 then
        str = "public/acJjry/ac_jjry_bg_v" ..self.vo.appear .. ".jpg"
    end
    G_rj(str)

    if self.vo and self.vo.appear and self.vo.appear == 3 then
        G_rj("public/acJjry/ac_jjry_body_v3.png")
        G_rp("public/acJjry/acJjry4")
    elseif self.vo and self.vo.appear and self.vo.appear == 4 then
        G_rj("public/acJjry/ac_jjry_body_v4.png")
        G_rp("public/acJjry/acJjry5")
        G_rp("public/acJjry/acJjry6")
        G_rp("public/acNewUI")
    elseif self.vo and self.vo.appear and self.vo.appear == 5 then
        G_rj("public/acJjry/ac_jjry_body_v5.png")
        G_rp("public/acJjry/acJjry7")
        G_rp("public/acJjry/acJjry8")
        G_rp("public/acNewUI")
    end

    eventDispatcher:removeEventListener("jjry.redPoint",self.redFunc)
    eventDispatcher:removeEventListener("jjry.close",self.closeFunc)
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
end
