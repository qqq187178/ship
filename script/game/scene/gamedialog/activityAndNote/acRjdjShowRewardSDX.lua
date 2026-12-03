acRjdjShowRewardSDX=newSmallDialog:new()

function acRjdjShowRewardSDX:new(boxIndex,boxState,btnStr,btnCallBack)
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    nc.boxIndex = boxIndex
    nc.boxState = boxState
    nc.btnStr = btnStr
    nc.btnCallBack = btnCallBack

    return nc
end

function acRjdjShowRewardSDX:disposeOther() 
    if self.btnCallBack then
        self.btnCallBack()
    end
end

function acRjdjShowRewardSDX:initContent()
    --展示内容的bg
    local tvBg=LuaCCScale9Sprite:createWithSpriteFrameName("newUI_bkg9.png",CCRect(14, 14, 1, 1),function ()end)
    tvBg:setAnchorPoint(ccp(0.5,0))
    tvBg:setContentSize(CCSizeMake(self.dialogWidth-15, self.dialogHeight-105-80))
    tvBg:setPosition(ccp(self.dialogWidth * 0.5,105))
    self.bgLayer:addChild(tvBg)

    --确定按钮
    local btnEnable = true
    local btnPic = "newUI_btn5.png"
    if self.boxState == "3" then
        btnEnable = false
    elseif self.boxState == "2" then
        btnPic = "newUI_btn6.png"
    end
    local function doHandler()
        if self.boxState == "1" then--1未完成 2已完成未领取 3已领取
            if self.btnCallBack then
                self.btnCallBack()
                self:close()
            end
        elseif self.boxState == "2" then
            local function realSwitchSubTab(fn,data)
                local ret,sData=base:checkServerData(data)
                if ret==true and sData.data.rjdj then
                    acRjdjVoApi:updateData(sData.data.rjdj) 
                    FormatItem2(sData.data.rjdj.reward, true, true)
                    G_dadian2("ac_rjdj_boxReward_"..self.boxIndex,1)
                    if self.btnCallBack then
                        self.btnCallBack()
                        self:close()
                    end
                end
            end
            socketHelper:rjdj_task(self.boxIndex,realSwitchSubTab)
        elseif self.boxState == "3" then
            if self.btnCallBack then
                self.btnCallBack()
                self:close()
            end
        end
    end
    local doItem=GetButtonItem(btnPic,btnPic,btnPic,doHandler,nil,self.btnStr,G_getLS(20,18))
    local doMenu=CCMenu:createWithItem(doItem)
    doMenu:setPosition(ccp(self.dialogWidth*0.5,55))
    doMenu:setTouchPriority(-(self.layerNum-1)*20-3)
    self.bgLayer:addChild(doMenu)
    doItem:setEnabled(btnEnable)
    
    self:showRewardItem(self.boxIndex)
    
end

function acRjdjShowRewardSDX:showRewardItem(boxIndex)
    local vo = acRjdjVoApi:getAcVo()
    local rewardItem = FormatItem(vo.acCfg.taskList[boxIndex].r,nil,true)
    local itemW = 90
    local itemSpace = 10
    local contentH = itemW
    local posX = 0
    local posY = 0
    local isOneRow = true
    local oneRowNum = 5
    if #rewardItem > oneRowNum then
        contentH = itemW * 2 + itemSpace
        posY = itemW + itemSpace
        isOneRow = false
    end

    local itemNode = CCNode:create()
    itemNode:setAnchorPoint(ccp(0.5,1))
    itemNode:setPosition(self.dialogWidth/2, self.dialogHeight-120)
    if isOneRow == true then
        itemNode:setContentSize(CCSizeMake(itemW * #rewardItem + itemSpace * (#rewardItem - 1),contentH))
    else
        itemNode:setContentSize(CCSizeMake(itemW * oneRowNum + itemSpace * (oneRowNum - 1),contentH))
    end
    self.bgLayer:addChild(itemNode)

    for k, v in pairs(rewardItem) do
        local rewardItem = G_addItem(itemNode, self.layerNum, ccp(posX,posY), itemW, v, {anchorCcp = ccp(0,0),isHideHasNum = true,isShowNum = true,touchNum = 3})
        if v.type=="p" then
            G_showPropDetail2(v.key,rewardItem,nil,nil,self.layerNum,nil,0,nil,-(self.layerNum-1)*20-3)
        end
        posX = posX + itemW + itemSpace
        if k == oneRowNum then
            if isOneRow == false then
                posY = 0
                posX = 0
            end
        end
    end
end