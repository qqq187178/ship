acZsbbxTab1=commonDialog:new()

function acZsbbxTab1:new()
    local nc={}
    setmetatable(nc, self)
    self.__index=self

    return nc
end 

function acZsbbxTab1:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent

    self:initTableView()
    return self.bgLayer
end

function acZsbbxTab1:initTableView()
    local vo = acZsbbxVoApi:getAcVo()

    --屏蔽层
    local topForbidBg2 = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),function()end)
    topForbidBg2:setTouchPriority(-(self.layerNum-1)*20-3)
    topForbidBg2:setContentSize(CCSizeMake(G_SW,291+80))
    topForbidBg2:setVisible(false)
    topForbidBg2:setAnchorPoint(ccp(1,1))
    topForbidBg2:setPosition(G_SW,G_SH)--150
    self.bgLayer:addChild(topForbidBg2,6)

    --bkg
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    local tab1Bkg =CCSprite:create("public/acZsbbx/ac_zsbbx_bkg.jpg")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    tab1Bkg:setAnchorPoint(ccp(0.5,1))
    tab1Bkg:setPosition(G_SW/2,G_SH-80-291)--150 
    self.bgLayer:addChild(tab1Bkg,2)

    G_addWrapLb(tab1Bkg, ccp(G_getW(tab1Bkg)/2,G_getH(tab1Bkg)-5), getlocal("ac_zsbbx_tab1Desc"), G_getLS(20,16), G_SW-20, {anchorCcp=ccp(0.5,1),lbType="center",fColor=G_subTabTitleColorSelected})

    --底部适配
    local bottomPic = LuaCCScale9Sprite:createWithSpriteFrameName("ac_zsbbx_bottom.png",CCRect(10, 10, 1, 1),function()end)
    bottomPic:setContentSize(CCSizeMake(G_SW,500))
    bottomPic:setAnchorPoint(ccp(0,0))
    bottomPic:setPosition(0,0)--150
    self.bgLayer:addChild(bottomPic,1)

    self:refreshFun()
end

function acZsbbxTab1:refreshFun()
    local vo = acZsbbxVoApi:getAcVo()
    if self.UIBkg ~= nil then
        self.UIBkg:removeFromParentAndCleanup(true)
        self.UIBkg = nil
    end
    self.UIBkg = CCNode:create()
    self.UIBkg:setPosition(0,0)
    self.bgLayer:addChild(self.UIBkg,2)

    local curDay = math.floor((base.serverTime-vo.st)/24/3600)+1--第几天 从1开始
    local curDayZc = "s_"..G_getWeeTs(base.serverTime)--当天零点的时间戳 索引vo.s使用
    local boxIdx = 0--箱子图片的索引
    for k, v in pairs(vo.s) do
        if v and v.gem and v.gem > 0 then
            boxIdx = boxIdx + 1
        end
    end
    if vo.s[curDayZc] == nil then
        vo.s[curDayZc] = {maxGem=vo.acCfg.initSave,gem=0}
    end

    local disNum = tostring(vo.dimPercent*100)
    local picSize = 30
    local discountLb = G_addLb(self.UIBkg, ccp(G_SW/2,G_SH-440), getlocal("ac_zsbbx_lb5"), G_getLS(20,14), {anchorCcp=ccp(1,0.5)})
    G_addSp(self.UIBkg, ccp(G_SW/2,discountLb:getPositionY()), "WeaponEffects_Num"..string.sub(disNum,1,1).."_mip_1.png", {anchorCcp=ccp(0,0.5),scale=1.2})
    G_addSp(self.UIBkg, ccp(G_SW/2+picSize*1,discountLb:getPositionY()), "WeaponEffects_Num"..string.sub(disNum,2,2).."_mip_1.png", {anchorCcp=ccp(0,0.5),scale=1.2})
    G_addSp(self.UIBkg, ccp(G_SW/2+picSize*2,discountLb:getPositionY()), "WeaponEffects_Num"..string.sub(disNum,3,3).."_mip_1.png", {anchorCcp=ccp(0,0.5),scale=1.2})
    G_addSp(self.UIBkg, ccp(G_SW/2+picSize*3,discountLb:getPositionY()), "WeaponEffects_per_mip_1.png", {anchorCcp=ccp(0,0.5),scale=1.2})

    local boxPic = G_addSp(self.UIBkg, ccp(G_SW/2-50,G_SH-G_is5x(950,850)), "ac_zsbbx_box"..boxIdx..".png", {anchorCcp=ccp(0.5,0)})

    G_addLb(self.UIBkg, ccp(75,boxPic:getPositionY()+110), getlocal("ac_zsbbx_lb3",{vo.totalGem,FormatItem(vo.acCfg.saveProp)[1].name}), G_getLS(20,14), {anchorCcp=ccp(0,0)})
    if curDay <= vo.acCfg.storeDays then
        local bkgSp,proSp,proLb = G_addPro(self.UIBkg, ccp(G_SW/2,boxPic:getPositionY()+70), "common_bar1.png", "common_bar2.png", vo.s[curDayZc].gem, vo.s[curDayZc].maxGem, {anchorX=0.5,isShowLb=true,scaleX=1.2})
        proLb:setScaleX(1/1.2)
        local lb1 = G_addLb(bkgSp, ccp(0,30), getlocal("ac_zsbbx_lb2"), G_getLS(20,14), {anchorCcp=ccp(0,0)})
        lb1:setScaleX(1/1.2)
    end

    local btnStr = getlocal("storage")
    local btnEnable = true
    if curDay > vo.acCfg.storeDays then
        btnStr = getlocal("daily_scene_get")
        if vo.getFlag ~= 0 then
            btnStr = getlocal("activity_hadReward")
            btnEnable = false
        end
        if vo.totalGem == 0 then
            btnEnable = false
        end
    else
        if math.min(playerVoApi:getGems(),(vo.s[curDayZc].maxGem - vo.s[curDayZc].gem)) == 0 then
            btnEnable = false
        end
    end

    local function btnFun()
        if curDay <= vo.acCfg.storeDays then --存储钻石
            local function sureToBuy(buyNum)
                local function realSwitchSubTab(fn,data)
                    local ret,sData=base:checkServerData(data)
                    if ret==true and sData.data.zsbbx then
                        acZsbbxVoApi:updateData(sData.data.zsbbx) 
                        self.parent:update()
                    end
                end
                socketHelper:zsbbx_store(buyNum,realSwitchSubTab)
                playerVoApi:setGems(playerVoApi:getGems()-buyNum)
                G_dadian2("ac_zzbbx_store",buyNum)
            end

            require "luascript/script/game/scene/gamedialog/activityAndNote/acZsbbxStoreSDialog"
            local sd=acZsbbxStoreSDialog:new()
            sd:init(self.layerNum+1,FormatItem(vo.acCfg.saveProp)[1],sureToBuy,math.min(playerVoApi:getGems(),(vo.s[curDayZc].maxGem - vo.s[curDayZc].gem)),1,getlocal("storage"))
        else --领取钻石
            local function realSwitchSubTab(fn,data)
                local ret,sData=base:checkServerData(data)
                if ret==true and sData.data.zsbbx then
                    acZsbbxVoApi:updateData(sData.data.zsbbx) 
                    self.parent:update()
                    local storeItem = FormatItem(vo.acCfg.saveProp)
                    storeItem[1].num = sData.data.addgems
                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),"123",28,nil,nil,nil,storeItem)
                    playerVoApi:setGems(playerVoApi:getGems()+sData.data.addgems)
                end
            end
            socketHelper:zsbbx_take(realSwitchSubTab)
        end
    end
    local storeBtn = G_addBtn(self.UIBkg, self.layerNum, ccp(G_SW/2,50), btnStr, "BtnRecharge.png", "BtnRecharge_Down.png", btnFun, {anchorCcp=ccp(0.5,0),enabled=btnEnable})
    local lb2 = G_addLb(storeBtn, ccp(G_getW(storeBtn)/2,80), getlocal("ac_zsbbx_lb4",{math.floor(vo.totalGem*vo.dimPercent),FormatItem(vo.acCfg.saveProp)[1].name}), G_getLS(20,14), {anchorCcp=ccp(0.5,0)})
    --G_addLb(storeBtn, ccp(G_getW(lb2)+30,80), "("..getlocal("ac_ghost_lb3",{vo.dimPercent*100})..")", G_getLS(20,14), {anchorCcp=ccp(0,0),fColor=G_PropertyColor22})

end

function acZsbbxTab1:updateUI()
    local vo = acZsbbxVoApi:getAcVo()
    if vo ~= nil then
        if activityVoApi:isStart(vo) == false then
            if self ~= nil then
                self:close()
            end
        elseif self ~= nil then
            if acZsbbxTab1:checkCanRefresh() == true then
                --在此刷新
                self:refreshFun()
            end
        end
    end
end

function acZsbbxTab1:dispose()
    spriteController:removeTexture("public/acZsbbx/ac_zsbbx_bkg.jpg")
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
end
