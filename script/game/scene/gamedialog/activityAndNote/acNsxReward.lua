acNsxReward = smallDialog:new()

function acNsxReward:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    return nc
end

function acNsxReward:init(layerNum)
    local vo=acNsxVoApi:getAcVo()

    self.layerNum = layerNum
    self.isTouch = false
    self.isUseAmi = true

    local titleStr=getlocal("ac_nsx_lb3")
    if vo.appear and vo.appear > 1 then
        titleStr=getlocal("ac_nsx_c"..vo.appear.."_lb3")
    end

    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("aD_smallBg.png", CCRect(134, 100, 2, 1), function()end)
    self.dialogLayer = CCLayer:create()
    dialogBg:setTouchPriority(-(layerNum - 1) * 20 - 2)
    self.dialogLayer:setBSwallowsTouches(true);
    self.bgLayer = dialogBg
    self.bgSize = CCSizeMake(G_SW*4/5, G_SH*4/5)
    self.bgLayer:setContentSize(self.bgSize)
    self:show()
    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    
    -- 背景遮罩
    local function touchLuaSpr()
        self:close()
    end
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png", CCRect(10, 10, 1, 1), touchLuaSpr);
    touchDialogBg:setTouchPriority(-(layerNum - 1) * 20 - 1)
    local rect = CCSizeMake(G_SW, G_VisibleSizeHeight)
    touchDialogBg:setContentSize(rect)
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(touchDialogBg, 1);
    sceneGame:addChild(self.dialogLayer, layerNum)
    self.dialogLayer:setPosition(ccp(0, 0))
    self.dialogLayer:addChild(self.bgLayer, 2);
    self.dialogLayer:setTouchPriority(-(layerNum - 1) * 20 - 1)
    
    --窗口标题
    local titleLb = GetTTFLabel(titleStr, G_t4)
    titleLb:setAnchorPoint(ccp(0.5, 0.5))
    self.bgLayer:addChild(titleLb)
    titleLb:setPosition(ccp(self.bgLayer:getContentSize().width / 2, self.bgLayer:getContentSize().height - 25))
    --关闭按钮、确认按钮
    local btnItem1=GetButtonItem("ac_common_close.png","ac_common_close_down.png","ac_common_close.png",touchLuaSpr)
    btnItem1:setScale(1)
    btnItem1:setAnchorPoint(ccp(1,1))
    local btn1=CCMenu:createWithItem(btnItem1);
    btn1:setTouchPriority(-(self.layerNum-1)*20-22);
    btn1:setPosition(ccp(self.bgSize.width,self.bgSize.height))
    self.bgLayer:addChild(btn1)

    local btnItem2=GetButtonItem("ac_common_btn15.png","ac_common_btn16.png","ac_common_btn15.png",touchLuaSpr,2,getlocal("confirm"),25)
    btnItem2:setScale(0.8)
    btnItem2:setAnchorPoint(ccp(0.5,0))
    local btn2=CCMenu:createWithItem(btnItem2);
    btn2:setTouchPriority(-(self.layerNum-1)*20-22);
    btn2:setPosition(ccp(self.bgSize.width/2,10))
    self.bgLayer:addChild(btn2)

    local titleStr1 = getlocal("ac_nsx_lb1")
    local titleStr2 = getlocal("ac_nsx_lb2")
    if vo.appear and vo.appear > 1 then
        titleStr1 = getlocal("ac_nsx_c"..vo.appear.."_lb1")
        titleStr2 = getlocal("ac_nsx_c"..vo.appear.."_lb2")
    end

    --积分展示
    local title1Bkg=G_addSp(self.bgLayer, ccp(self.bgLayer:getContentSize().width/2,self.bgLayer:getContentSize().height-45), "ac_common_rd_title_bkg.png", {anchorCcp=ccp(0.5,1)})
    title1Bkg:setScaleX(self.bgLayer:getContentSize().width/G_getW(title1Bkg))
    local titel1=G_addLb(self.bgLayer, ccp(G_getW(self.bgLayer)/2, self.bgLayer:getContentSize().height-45-G_getH(title1Bkg)/2), titleStr1, G_getLS(20,16), {anchorCcp=ccp(0.5,0.5)})


    self.tvW=self.bgLayer:getContentSize().width
    self.cellH=180
    self.tvLen=0
    for k, v in pairs(vo.acCfg.drawRewardList)do
        self.tvLen = self.tvLen + 1
    end
    local function callFun(cell,idx,cellH)
        self:tvHandler1(cell,idx,cellH)
    end
    local function callFun2(isMoved)
        self.isMoved = isMoved
    end
    self.tv = G_addTv(self.bgLayer, ccp(0,self.bgLayer:getContentSize().height/2), self.layerNum, CCSizeMake(self.tvW, self.bgLayer:getContentSize().height/2-45-G_getH(title1Bkg)), callFun, callFun2, self.cellH, self.tvLen)

    
    --道具展示
    local title2Bkg=G_addSp(self.bgLayer, ccp(self.bgLayer:getContentSize().width/2,self.bgLayer:getContentSize().height/2), "ac_common_rd_title_bkg.png", {anchorCcp=ccp(0.5,1)})
    title2Bkg:setScaleX(self.bgLayer:getContentSize().width/G_getW(title2Bkg))
    G_addLb(self.bgLayer, ccp(G_getW(self.bgLayer)/2, self.bgLayer:getContentSize().height/2-G_getH(title2Bkg)/2), titleStr2, G_getLS(20,16), {anchorCcp=ccp(0.5,0.5)})

    self.cellH2=130
    self.tvLen2=math.ceil(#FormatItem(vo.acCfg.pool)/3)
    local function callFun3(cell,idx,cellH)
        self:tvHandler2(cell,idx,cellH)
    end
    local function callFun4(isMoved)
        self.isMoved2 = isMoved
    end
    self.tv2 = G_addTv(self.bgLayer, ccp(0,btnItem2:getContentSize().height+20), self.layerNum, CCSizeMake(self.tvW, self.bgLayer:getContentSize().height/2-btnItem2:getContentSize().height-30-G_getH(title2Bkg)), callFun3, callFun4, self.cellH2, self.tvLen2)
end

--积分展示
function acNsxReward:tvHandler1(cell,idx,cellH)
    local vo=acNsxVoApi:getAcVo()

    local itemW = cellH/3
    local itemX = 0
    local itemY = cellH*2/3
    local nsxItemCount=0
    local nsxStampTb = FormatItem(vo.acCfg.drawShowProp)
    local lbStr2 = getlocal("ac_nsx_lb14")
    if vo.appear and vo.appear > 1 then
        lbStr2 = getlocal("ac_nsx_c"..vo.appear.."_lb14")
    end
    for k, v in pairs(vo.acCfg.drawRewardList)do
        if v.index == idx + 1 then
            --三枚图章
            for i = 1, #k, 1 do
                for j = 1, string.sub(k,i,i), 1 do
                    G_addItem(cell, self.layerNum, ccp(itemX + nsxItemCount * itemW,itemY), itemW, nsxStampTb[i], {anchorCcp=ccp(0,0), touchNum=2, isShowNum=false})
                    nsxItemCount = nsxItemCount + 1
                end
                if nsxItemCount == 3 then --每次抽奖总共抽出三枚图章
                    break
                end
            end
            --图章组合的名称以及获得多少爱意和甘露，爱意以及甘露的图标ac_zglb_lb9
            G_addItem(cell, self.layerNum, ccp(G_getW(self.bgLayer),itemY), itemW, FormatItem(vo.acCfg.rankProp)[1], {anchorCcp=ccp(1,0), touchNum=2, isShowNum=false})
            G_addItem(cell, self.layerNum, ccp(G_getW(self.bgLayer)-itemW,itemY), itemW, FormatItem(vo.acCfg.shopProp)[1], {anchorCcp=ccp(1,0), touchNum=2, isShowNum=false})

            local lbStr = getlocal("ac_nsx_lb"..idx+4)
            if vo.appear and vo.appear > 1 then
                lbStr = getlocal("ac_nsx_c"..vo.appear.."_lb"..idx+4)
            end
            G_addLb(cell, ccp(0,cellH/3), lbStr, G_getLS(30,16), {anchorCcp=ccp(0,0)})
            if v.isShow == 1 then
                G_addLb(cell, ccp(G_getW(self.bgLayer),cellH/3), getlocal("ac_zglb_lb9",{v.rankPropNums}), G_getLS(30,16), {anchorCcp=ccp(1,0)})
            end
            if v.buffId ~= nil then
                G_addLb(cell, ccp(0,0), lbStr2, G_getLS(30,16), {anchorCcp=ccp(0,0)})
            end

            break

        end
    end

end

--道具展示
function acNsxReward:tvHandler2(cell,idx,cellH)
    local vo=acNsxVoApi:getAcVo()

    local itemW = cellH*5/6
    local nsxRewardTb = FormatItem(vo.acCfg.pool)
    local nsxShowFdj = {nil,nil,nil}

    for i = 1, 3, 1 do
        if nsxRewardTb[idx*3+i].type=="p" then
            nsxShowFdj[i] = true
        end
    end
    G_addItem(cell, self.layerNum, ccp(0,cellH/2), itemW, nsxRewardTb[idx*3+1], {anchorCcp=ccp(0,0.5), touchNum=2, isShowNum=true, showFdj=nsxShowFdj[1]})
    G_addItem(cell, self.layerNum, ccp(G_getW(self.bgLayer)/2,cellH/2), itemW, nsxRewardTb[idx*3+2], {anchorCcp=ccp(0.5,0.5), touchNum=2, isShowNum=true, showFdj=nsxShowFdj[2]})
    G_addItem(cell, self.layerNum, ccp(G_getW(self.bgLayer),cellH/2), itemW, nsxRewardTb[idx*3+3], {anchorCcp=ccp(1,0.5), touchNum=2, isShowNum=true, showFdj=nsxShowFdj[3]})

end

function acNsxReward:dispose()
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
    self = nil
end

