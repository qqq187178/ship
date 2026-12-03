-- 军营箱子 选择家具弹板
acJyxzSelectSD=newSmallDialog:new()

function acJyxzSelectSD:new(selectCallBack)
	local nc={}
	setmetatable(nc,self)
	self.__index=self

    nc.callBack = selectCallBack

	return nc
end

function acJyxzSelectSD:disposeOther()

end

function acJyxzSelectSD:addSwitchContent()
    local pageParent = G_addScale9Sp(self.bgLayer, ccp(self.dialogWidth*0.5, self.dialogHeight*0.5), "BlackAlphaBg.png", CCRect(10, 10, 1, 1), CCSizeMake(G_SW, G_SH), {anchorCcp=ccp(0.5, 0.5), childNum=1, opacity=0})

    local furnCfgTb = acJyxzVoApi:getAcCfg("furniture")

    local maxPageNum = #furnCfgTb

    local function creatFurnItemCallBack(pageId, ischeck)
        local imgStr = "ac_jyxz_furnIconBg.png"
        local bgSp = CCSprite:createWithSpriteFrameName(imgStr)
        G_addSp(bgSp, getCenterPoint(bgSp), "ac_jyxz_furn"..pageId..".png",{anchorCcp=ccp(0.5, 0.5), childNum=1})
        G_addWrapLb(bgSp, ccp(G_getW(bgSp)*0.5, -30), getlocal("dormitory_furnType"..pageId), G_getLS(26, 24), G_getW(bgSp)-10, {anchorCcp=ccp(0.5, 0.5),lbType="center",tag=111})

        return bgSp
    end

    local function turnPageCallback(pageId)
        if self.furnPage and self.furnPage.refreshItem then
            self.furnPage:refreshItem(pageId, false)
        end
    end

    local function showPageDetail(pageId)
        self.selectIdx = pageId

        for k, v in pairs(self.furnPage.pageList) do
            if v then
                local scrollItem = v:getChildByTag(10)
                local nameLb = tolua.cast(scrollItem:getChildByTag(111),"CCLabelTTF")
                if nameLb and G_isNull(nameLb) == false and nameLb.setColor then
                    if v:getTag() == self.selectIdx then
                        nameLb:setColor(G_subTitleColor)
                    else
                        nameLb:setColor(G_ColorWhite)
                    end
                end

            end
        end
    end

    local slideAreaW=self.dialogWidth
    local pageX = (G_SW - self.dialogWidth)/2
    local pageY = (G_SH - self.dialogHeight)/2+180
    local slideAreaW, slideAreaH = self.dialogWidth, 200
    local slideArea = CCRect(pageX, pageY, slideAreaW, slideAreaH)
    local item_scaleTb = {0.75, 0.75, 0.75, 0.85, 0.75, 0.75, 0.75}
    local itemY = slideAreaH/2
    local item_posTb = {ccp(slideAreaW*0.5-290, itemY), ccp(slideAreaW*0.5-190, itemY), ccp(slideAreaW*0.5 - 105, itemY), ccp(slideAreaW*0.5, itemY), ccp(slideAreaW*0.5+105, itemY), ccp(slideAreaW*0.5 + 190, itemY), ccp(slideAreaW*0.5+290, itemY)}
    
    local targetTintTb = {180, 180, 180, 255, 180, 180, 180}

    require "luascript/script/global/ScrollPage"
    local controller = {pos = item_posTb, scale = item_scaleTb, tint = targetTintTb, mt = 0.3, slideArea = slideArea, createScrollItemCallback = creatFurnItemCallBack, turnPageCallback = turnPageCallback, callback = showPageDetail, scrollArrow = {pic = "ac_jyxz_sArrow.png"}, priority = (-(self.layerNum - 1) * 20 - 4)}

    local pageIdArr = {}
    for k = 1, 5 do
        local page = self.selectIdx + (k - 3)
        if page > maxPageNum then
            page = page - maxPageNum
        elseif page <= 0 then
            page = page + maxPageNum
        end
        table.insert(pageIdArr, page)
    end

    local furnPage = ScrollPage:create(pageIdArr, maxPageNum, controller, self.layerNum)
    furnPage.bgLayer:setPosition(0, 0)
    pageParent:addChild(furnPage.bgLayer, 1)

    self.furnPage = furnPage

    showPageDetail(self.selectIdx)

end

function acJyxzSelectSD:initContent()
    G_addSp(self.bgLayer,ccp(self.dialogWidth/2,self.dialogHeight-50),"newUI_bkg10.png",{anchorCcp=ccp(0.5,1), childNum=0, noTouch=true})
    
    self.selectIdx = 1
    local acVo = activityVoApi:getActivityVo("jyxz")
    if acVo.cid and acVo.cid > 0 then
        self.selectIdx = acVo.cid
    end
    -- 选择家具的部分
    self:addSwitchContent()

    -- 箭头
    local lb_curSelect = G_addLb(self.bgLayer, ccp(self.dialogWidth*0.5, 120), getlocal("ac_jyxz_curSelect"), 20, {anchorCcp=ccp(0.5, 1), childNum=2})
    G_addSp(self.bgLayer, ccp(self.dialogWidth*0.5, lb_curSelect:getPositionY()), "ac_jyxz_vArrow.png",{anchorCcp=ccp(0.5, 0), childNum=1})

    -- 选择按钮
    local function btnHandler()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

        local function reqCallBack()
            G_showTipsDialog(getlocal("ac_hhjj_lb4"))
            if self.callBack then
                self.callBack()
            end
            self:close()
        end

        acJyxzVoApi:choice(self.selectIdx, reqCallBack)
    end
    local btnChoose = G_addBtn(self.bgLayer, self.layerNum, ccp(self.dialogWidth/2, 52), getlocal("confirm"), "newUI_btn5.png", "newUI_btn5.png", btnHandler, {anchorCcp=ccp(0.5, 0.5), childNum=5, touchNum=7})
end