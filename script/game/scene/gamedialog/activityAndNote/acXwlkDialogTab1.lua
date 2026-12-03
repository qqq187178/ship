-- 活动星外来客 第1页
acXwlkDialogTab1={}

function acXwlkDialogTab1:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self

	return nc
end

function acXwlkDialogTab1:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
	self.layerNum=layerNum
	self.parent=parent

	self:initContent()

	return self.bgLayer
end

function acXwlkDialogTab1:initContent()
	
    G_addSp_noPlist(self.bgLayer, "public/acXwlk/acXwlk_tab1Bg.jpg", ccp(0,G_SH-80), {anchorCcp=ccp(0,1), childNum=0})

    local paramTb = {}
    G_addInfoBtn(self.bgLayer, self.layerNum, ccp(G_SW-50, G_SH-170), 2, "acXwlk_tab1_info", {touchNum=6,anchorCcp=ccp(0.5,0.5), paramTb=paramTb, childNum=5})

    G_addScale9Sp(self.bgLayer, ccp(G_SW/2,G_SH-220), "acXwlk_bgFragment.png", CCRect(5, 15, 2, 2), CCSizeMake(G_SW, 30), {anchorCcp=ccp(0.5,0.5), childNum=5})
    
    self.chargeNumLb = G_addWrapLb(self.bgLayer, ccp(G_SW/2,G_SH-220), getlocal("acXwlk_chargeNum",{acXwlkVoApi:getVoData("chargeNum")}), G_getLS(22,18), 500, {anchorCcp=ccp(0.5,0.5), childNum=5, lbType="center", lbTypeV="center", fColor=ccc3(101,227,254)})

    self:initStar()
end

function acXwlkDialogTab1:initStar()

    if G_isNull(self.contentLayer) == false then
        self.contentLayer:removeFromParentAndCleanup(true)
        self.contentLayer = nil
    end

    self.contentLayer = CCLayer:create()
    self.contentLayer:setContentSize(CCSizeMake(G_VisibleSizeWidth, G_VisibleSizeHeight))
    self.contentLayer:setPosition(0, 0)
    self.bgLayer:addChild(self.contentLayer)
    
    local posTb = {ccp(75.5, 316.5),ccp(210.5, 316.5),ccp(345.5, 316.5),ccp(480.5, 316.5),ccp(563.5, 448.5),ccp(428.5, 448.5),ccp(293.5, 448.5),ccp(158.5, 448.5),ccp(74.5, 580.5),ccp(209.5, 580.5),ccp(344.5, 580.5),ccp(479.5, 580.5),ccp(563.5, 712.5),ccp(425.5, 712.5),ccp(293.5, 712.5),ccp(158.5, 712.5),ccp(75.5, 848.5),ccp(210.5, 848.5),ccp(345.5, 848.5),ccp(480.5, 848.5)}

    local function clickHandler(p1,p2,tag)
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        local idx = tag - 100
        local cfg = acXwlkVoApi:getCfg("topUpList")[idx]
        local rewardTb = FormatItem(cfg.r,nil,true)
        local btnTb = {}
        local function rewardHandler()
            if G_checkClickEnable()==false then
                do return end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)
            if acXwlkVoApi:getStarStatus(idx) == 1 then
                local function rwdCallBack()
                    self:refreshStarShow(idx)
                end
                acXwlkVoApi:requestChargeRwd(rwdCallBack,idx)
            end
        end
        btnTb.handler = rewardHandler
        btnTb.name = getlocal("daily_scene_get")
        local starStatus = acXwlkVoApi:getStarStatus(idx)
        if starStatus == 0 then
            btnTb.name = getlocal("confirm")
        elseif starStatus == 2 then
            btnTb.name = getlocal("activity_hadReward")
            btnTb.click = false
        end
        G_showRewardSmallDialog2(self.layerNum+1,rewardTb,{btnTb},getlocal("acXwlk_chargeRwdTitle"),nil,getlocal("acXwlk_chargeRwdTopDesc"),300,{showNum=true})
    end

    local cfg = acXwlkVoApi:getCfg("topUpList")
    local starNum = #cfg
    for k, v in pairs(cfg) do
        local posY = G_SH - posTb[k].y - 7
        local iconSp=G_addSp(self.contentLayer, ccp(posTb[k].x,posY), "acXwlk_starIcon"..(1 + (v.ifEffect or 0))..acXwlkVoApi:getStarStatus(v.index)..".png", {tag=v.index, noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=3})
        local iconTouchSp = G_addSp(self.contentLayer, ccp(posTb[k].x,posY), "acXwlk_starIcon"..(1 + (v.ifEffect or 0))..acXwlkVoApi:getStarStatus(v.index)..".png", {tag=100+v.index, callFun=clickHandler, anchorCcp=ccp(0.5,0.5), childNum=2, layerNum=self.layerNum, touchNum=3})
        iconTouchSp:setVisible(false)

        local goldSp = G_addSp(self.contentLayer, ccp(G_getPx(iconSp)-15,posY-52), "IconGold.png", {noTouch=true, anchorCcp=ccp(1,0.5), childNum=3, })
        
        local goldNumLb = G_addLb(self.contentLayer, ccp(G_getPx(iconSp)-10,G_getPy(goldSp)), v.topUp, 19, {anchorCcp=ccp(0,0.5), childNum=3})

        if v.line ~= nil then
            local anchor
            if v.line == 2 then
                anchor = ccp(0,1)          
            elseif v.line == 3 then
                anchor = ccp(1,1)
            else
                if math.ceil(k / 4) % 2 == 1 then
                    anchor = ccp(0,0.5)
                else
                    anchor = ccp(1,0.5)
                end
            end
            local lineSp = G_addSp(self.contentLayer, ccp(G_getPx(iconSp),G_getPy(iconSp)), self:getLinePic(k), {tag=1000+v.index, noTouch=true, anchorCcp=anchor, childNum=1, })
        end
        self:refreshStarShow(k)
    end

end

function acXwlkDialogTab1:getLinePic(idx)
    local linePic
    local cfg = acXwlkVoApi:getCfg("topUpList")[idx]
    if acXwlkVoApi:getStarStatus(idx+1) > 0 then
        linePic = 2
    else
        linePic = 1
    end
    return "acXwlk_line"..(linePic)..cfg.line..".png"
end

function acXwlkDialogTab1:refreshStarShow(idx)
    if self.parent and self.parent:checkCanRefresh() == true and G_isNull(self.contentLayer) == false then
        local sp = tolua.cast(self.contentLayer:getChildByTag(idx),"CCSprite")
        local cfg = acXwlkVoApi:getCfg("topUpList")[idx]
        if sp then
            local status = acXwlkVoApi:getStarStatus(idx)
            local pic = "acXwlk_starIcon"..(1 + (cfg.ifEffect or 0))..status..".png"
            G_changeSprite(sp, pic)
            if status == 1 then
                G_addOneEff(sp, ccp(G_getW(sp)/2, G_getH(sp)/2), 10, "acXwlk_starEff_", {tag=55,delay=0.1,childNum=1,blendInfo={GL_SRC_ALPHA,GL_ONE}})
            elseif status == 2 then
                local effSp = tolua.cast(sp:getChildByTag(55),"CCSprite")
                if effSp then
                    effSp:removeFromParentAndCleanup(true)
                    effSp = nil
                end
            end
        end
    end
end

function acXwlkDialogTab1:dispose()
    self.tv = nil
	if self.bgLayer then
		self.bgLayer:removeFromParentAndCleanup(true)
		self.bgLayer = nil
	end
	
	self = nil

    G_rj("public/acXwlk/acXwlk_tab1Bg.jpg")
end
