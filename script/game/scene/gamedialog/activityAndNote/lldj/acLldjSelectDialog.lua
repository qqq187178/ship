--[[
    选择主题界面
]]

acLldjSelectDialog = commonDialog:new()

function acLldjSelectDialog:new(lun)
    local nc = {
    }
    setmetatable(nc, self)
    self.__index = self

    self.layerNum = layerNum
    self.currentSelectIdx = nil --当前选中第一个还是第二个
    self.timeCount = 0 --统计秒
    self.clickThemeBtn = false --玩家是否点击过按钮
    self.lun = lun
    return nc
end

function acLldjSelectDialog:dispose()

end

function acLldjSelectDialog:initTableView()

    self.panelLineBg:setVisible(false)

    self.ti, self.yl = acLldjVoApi:getThemeCfg()

    local posY = G_SH - 80
    --背景图
    self.bg=G_addSp_noPlist(self.bgLayer, "public/lldj/lldj_select_bg1.jpg",ccp(0, posY),{anchorCcp = ccp(0, 1)})
    
    --确认按钮
    local function sureSelect()
        -- local reward = self.ti[1].r 
        -- acLldjVoApi:openShowSelectReward( self.layerNum + 1, reward )

        if not self.currentSelectIdx then --提示
                smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10),
                    getlocal("lldj_noSelectTips"), 28)
            return
        end
        
        acLldjVoApi:setTheme(self.currentSelectIdx, function(reward)
            --去领奖励，然后显示奖励面板
            acLldjVoApi:openShowSelectReward( self.layerNum + 1, reward )
            --刷新主界面
            eventDispatcher:dispatchEvent("lldj.main.refresh", nil)
            self:close() --关闭本页面
        end)

        self.clickThemeBtn = true
    end
    G_addBtn(self.bgLayer, self.layerNum, ccp(G_SW * 0.5, 15), getlocal("accessory_promoteSelectSure"), "newUI_btn4.png", "newUI_btn4.png", sureSelect, {touchNum=5, anchorCcp=ccp(0.5,0)})

    --军徽 主题1
    local centerX = G_SW * 0.5
    local py=G_is5x(180, 90)
    local pos1 = ccp(centerX - 140 - 15, py)
    self.selectSp1=self:createCell(self.bgLayer, pos1, 1)
    --战机 主题2
    local pos2 = ccp(centerX + 140 + 15, py)
    self.selectSp2=self:createCell(self.bgLayer, pos2, 2)
end


function acLldjSelectDialog:createCell(parent, pos, index)
    local info = self.ti[index] or {} --预览用的数据
    local selectCall = function()
        self.clickThemeBtn = true
        self.currentSelectIdx = index
        -- self:initTableView()
        self.selectSp1:setVisible(false)
        self.selectSp2:setVisible(false)
        self["selectSp"..index]:setVisible(true)
    end

    local function selectFun()
        selectCall()
    end
    --背景
    local bg=G_addSp(parent,pos, "acLldj_select_ItemBkg.png", {anchorCcp=ccp(0.5,0), layerNum=self.layerNum, touchNum=3, callFun=selectFun})
    
    local spScale=0.6
    local sysId = info.id[1]
    local ret = acLldjVoApi:getVo():getThemeById(index)
    local pic = ret.pic2
    local nameKey = ret.nameKey
    local takeKey = ret.takeKey
    local desKey = ret.desKey
    local themeKey = ret.themeKey

    local posY = G_getH(bg) - 56
    local iconSp = G_addSp(bg, ccp(G_getW(bg) * 0.5,posY ),pic, {anchorCcp=ccp(0.5, 0), scale=spScale+0.1, childNum=10}  )
    
    --图标特效
    if G_checkIsSameNumber(themeKey, 3) or G_checkIsSameNumber(themeKey, 4) then
        acLldjVoApi:addThemeSpEff(iconSp, getCenterPoint(iconSp), themeKey)
    end

    --名字
    local nameSp=G_addSp(iconSp,ccp(G_getW(iconSp) * 0.5, 50), "acLldj_select_nameBkg.png", {anchorCcp=ccp(0.5,0), childNum=4})
    G_addLb(nameSp, G_getC(nameSp), getlocal(nameKey) , G_getLS(25, 18),{anchorCcp = ccp(0.5, 0.5)})
    --描述
    posY = posY - 20
    local desStr = getlocal(takeKey) --getlocal("lldj_select_take", {getlocal(takeKey), self.lun} ) 
    local desLb1 = G_addWrapLb(bg, ccp(G_getW(bg) * 0.5, posY), desStr, G_getLS(25, 20), 200, 
            {bold = true, lbType = "center", fColor = ccc3(255,207,61), anchorCcp = ccp(0.5, 1)} )
    --描述2
    posY = posY - G_getH(desLb1) - 20
    local desStr2 = getlocal(desKey)
    G_addWrapLb(bg, ccp(G_getW(bg) * 0.5, posY), desStr2, G_getLS(22, 18), 200, 
            { lbType = "center", anchorCcp = ccp(0.5, 1)} )
    --宝箱
    local rewardList = FormatItem(info.r,nil,true)
    local preInfo = self.yl[index] or {} --预览用的数据
    local rewardList2 = FormatItem(preInfo.r,nil,true)
    local function clickBox()
        local data = {}
              data.desStr1 = getlocal("lldj_select_pre")  
              data.rewardlist1 = rewardList
              data.desStr2 = getlocal("lldj_pre_tip")  
              data.rewardlist2 = rewardList2

        acLldjVoApi:openSelectBoxPreview( self.layerNum + 1, data)
        selectCall()
    end
    local taskBtn=G_addBtn(bg, self.layerNum, ccp(G_getW(bg) * 0.5, 40), "", "acLldj_select_box_close.png", "acLldj_select_box_close.png", clickBox, {touchNum=5, anchorCcp=ccp(0.5,0), scale=spScale})

    --标题  
    local tipLb = G_addWrapLb(bg, ccp( G_getW(bg) * 0.5, 180), getlocal("lldj_select_boxTip"),G_getLS(22, 18), 200, { lbType = "center",  anchorCcp = ccp(0.5, 0)} )
    

    --如果选中加个选中框
    -- if self.currentSelectIdx and self.currentSelectIdx == index then
        local selectSp=G_addScale9Sp(bg, getCenterPoint(bg), "lldj_select_flag.png",
                CCRect(15, 15, 2, 2), CCSizeMake( G_getW(bg), G_getH(bg)),
                {anchorCcp=ccp(0.5, 0.5)} )
        selectSp:setVisible(false)
        return selectSp
    -- end
end


return acLldjSelectDialog