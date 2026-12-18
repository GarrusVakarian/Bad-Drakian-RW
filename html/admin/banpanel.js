document.addEventListener('DOMContentLoaded', function () {
    var rolesSection = document.getElementById('ban-roles');
    if (!rolesSection) {
        return;
    }

    var filter = document.getElementById('ban-role-filter');
    var count = document.getElementById('ban-role-count');
    var noRoles = document.getElementById('ban-no-roles');
    var groups = rolesSection.querySelectorAll('.ban-role-group');
    var roleType = document.getElementById('role');

    function refreshSelection() {
        var total = 0;
        for (var i = 0; i < groups.length; i++) {
            var roles = groups[i].querySelectorAll('.ban-role input');
            var selected = groups[i].querySelectorAll('.ban-role input:checked').length;
            var groupCheck = groups[i].querySelector('.ban-group-control input');
            groupCheck.checked = selected > 0 && selected === roles.length;
            groupCheck.indeterminate = selected > 0 && selected < roles.length;
            total += selected;
        }
        count.textContent = total + ' selected';
    }

    function filterRoles() {
        var query = filter.value.toLowerCase().trim();
        var anyVisible = false;
        for (var i = 0; i < groups.length; i++) {
            var roles = groups[i].querySelectorAll('.ban-role');
            var groupVisible = false;
            for (var j = 0; j < roles.length; j++) {
                var name = roles[j].querySelector('.ban-role-name').textContent;
                var matches = name.toLowerCase().indexOf(query) !== -1;
                roles[j].hidden = !matches;
                groupVisible = groupVisible || matches;
            }
            groups[i].hidden = !groupVisible;
            // Keep bulk selection scoped to the full group and accessible only with no filter.
            groups[i].querySelector('.ban-group-control').hidden = !!query;
            anyVisible = anyVisible || groupVisible;
        }
        noRoles.hidden = anyVisible;
    }

    function updateScope() {
        rolesSection.hidden = !roleType.checked;
    }

    for (var i = 0; i < groups.length; i++) {
        groups[i].addEventListener('change', function (event) {
            var groupCheck = this.querySelector('.ban-group-control input');
            if (event.target === groupCheck) {
                var roles = this.querySelectorAll('.ban-role input');
                for (var j = 0; j < roles.length; j++) {
                    roles[j].checked = groupCheck.checked;
                }
            }
            refreshSelection();
        });
    }

    filter.hidden = false;
    filter.addEventListener('input', filterRoles);
    filter.addEventListener('keydown', function (event) {
        if (event.key === 'Enter' || event.keyCode === 13) {
            event.preventDefault();
        }
    });
    roleType.addEventListener('change', updateScope);
    document.getElementById('server').addEventListener('change', updateScope);
    filterRoles();
    refreshSelection();
    updateScope();
});
